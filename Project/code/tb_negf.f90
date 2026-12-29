module tb_negf
  use tb_params, only: dp, G0_SI, KB_EV, sim_config_t
  use ieee_arithmetic, only: ieee_is_finite
  use tb_linalg, only: cmat_inv
  use tb_model,  only: graphene_orth_cell_matrices
  implicit none
  private
  public :: run_negf_transport, potential_fraction

contains

  subroutine surface_gf_lopez_sancho(z, H00, V_fwd, g_surf)
    ! Computes semi-infinite lead surface Green's function g_surf = (z*I - H_eff)^{-1}
    ! where coupling from surface cell toward the next lead cell is V_fwd.
    ! Lopez-Sancho decimation algorithm (quadratically convergent).
    complex(dp), intent(in)  :: z
    complex(dp), intent(in)  :: H00(4, 4), V_fwd(4, 4)
    complex(dp), intent(out) :: g_surf(4, 4)

    complex(dp) :: eps_s(4, 4), eps_b(4, 4), alpha(4, 4), beta(4, 4)
    complex(dp) :: zI(4, 4), inv_m(4, 4), t1(4, 4), t2(4, 4)
    integer :: i, iter
    real(dp) :: err

    zI = cmplx(0.0_dp, 0.0_dp, dp)
    do i = 1, 4
      zI(i, i) = z
    end do

    eps_s = H00
    eps_b = H00
    alpha = V_fwd
    beta  = conjg(transpose(V_fwd))

    do iter = 1, 60
      call cmat_inv(4, zI - eps_b, inv_m)
      t1 = matmul(alpha, matmul(inv_m, beta))
      t2 = matmul(beta,  matmul(inv_m, alpha))
      eps_s = eps_s + t1
      eps_b = eps_b + t1 + t2
      alpha = matmul(alpha, matmul(inv_m, alpha))
      beta  = matmul(beta,  matmul(inv_m, beta))

      err = maxval(abs(alpha)) + maxval(abs(beta))
      if (.not. ieee_is_finite(err)) error stop 'Non-finite surface Green function iteration'
      if (err < 1.0e-12_dp) exit
    end do
    if (iter > 60) error stop 'Surface Green function did not converge in 60 iterations'

    call cmat_inv(4, zI - eps_s, g_surf)
  end subroutine surface_gf_lopez_sancho

  subroutine compute_negf_transmission(cfg, bias, egrid, trans, trans_sq)
    ! Transverse average of the coherent transmission <T> and, optionally, <T^2>.
    ! The cell-to-cell coupling H01 has rank one, so each ky carries at most one
    ! channel and the squared trace is the squared channel transmission.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: bias
    real(dp), intent(out) :: egrid(cfg%negf_ne), trans(cfg%negf_ne)
    real(dp), intent(out), optional :: trans_sq(cfg%negf_ne)

    integer :: ne, nky, nx, ie, iky, ix, i
    real(dp) :: de, ky_red, t_ky, t_sum, t2_sum, wt
    real(dp) :: sq(cfg%negf_ne)
    complex(dp) :: z, iu
    complex(dp) :: H00(4, 4), H01(4, 4), H10(4, 4)
    complex(dp) :: gs_L(4, 4), gs_R(4, 4), sig_L(4, 4), sig_R(4, 4)
    complex(dp) :: gam_L(4, 4), gam_R(4, 4)
    complex(dp) :: M(4, 4), g_i(4, 4), G_1N(4, 4), T_mat(4, 4)

    iu = cmplx(0.0_dp, 1.0_dp, dp)
    ne  = cfg%negf_ne
    nky = cfg%negf_nky
    nx  = cfg%negf_nx_dev
    de = (cfg%negf_emax - cfg%negf_emin) / real(max(1, ne - 1), dp)
    do ie = 1, ne
      egrid(ie) = cfg%negf_emin + real(ie - 1, dp) * de
    end do

    !$omp parallel do default(shared) &
    !$omp private(ie, iky, ix, i, ky_red, z, H00, H01, H10, gs_L, gs_R, sig_L, sig_R, &
    !$omp         gam_L, gam_R, M, g_i, G_1N, T_mat, t_ky, t_sum, t2_sum, wt) &
    !$omp schedule(dynamic, 1)
    do ie = 1, ne
      z  = cmplx(egrid(ie), cfg%negf_eta, dp)
      t_sum = 0.0_dp
      t2_sum = 0.0_dp

      ! Time reversal gives T(ky) = T(-ky), so sum half the zone with weight 2.
      do iky = 0, nky / 2
        wt = 2.0_dp
        if (iky == 0 .or. 2 * iky == nky) wt = 1.0_dp
        ky_red = real(iky, dp) / real(nky, dp)
        call graphene_orth_cell_matrices(ky_red, cfg, H00, H01)
        H10 = conjg(transpose(H01))

        ! Lead bands follow the bias; negf_lead_shift < 0 dopes both leads n-type.
        call surface_gf_lopez_sancho(z - bias/2 - cfg%negf_lead_shift, H00, H10, gs_L)
        sig_L = matmul(H10, matmul(gs_L, H01))
        call surface_gf_lopez_sancho(z + bias/2 - cfg%negf_lead_shift, H00, H01, gs_R)
        sig_R = matmul(H01, matmul(gs_R, H10))

        gam_L = iu * (sig_L - conjg(transpose(sig_L)))
        gam_R = iu * (sig_R - conjg(transpose(sig_R)))

        ! Recursive Green function: add one cell at a time, keeping only G_{1,ix}.
        do ix = 1, nx
          M = -H00
          do i = 1, 4
            M(i, i) = M(i, i) + z - bias * potential_fraction(cfg, ix, i)
          end do
          if (ix == 1) then
            M = M - sig_L
          else
            M = M - matmul(H10, matmul(g_i, H01))
          end if
          if (ix == nx) M = M - sig_R
          call cmat_inv(4, M, g_i)
          if (ix == 1) then
            G_1N = g_i
          else
            G_1N = matmul(G_1N, matmul(H01, g_i))
          end if
        end do

        ! Fisher-Lee: Tr[gam_L G_1N gam_R G_1N^dagger]
        T_mat = matmul(gam_L, matmul(G_1N, matmul(gam_R, conjg(transpose(G_1N)))))
        t_ky = 0.0_dp
        do i = 1, 4
          t_ky = t_ky + real(T_mat(i, i), dp)
        end do
        t_sum  = t_sum + wt * t_ky
        t2_sum = t2_sum + wt * t_ky**2
      end do

      trans(ie) = t_sum / real(nky, dp)
      sq(ie) = t2_sum / real(nky, dp)
      ! Round-off can leave a tiny negative trace when transport is forbidden.
      if (.not. ieee_is_finite(trans(ie)) .or. trans(ie) < -1.0e-12_dp) error stop 'Invalid transmission'
    end do
    !$omp end parallel do
    if (present(trans_sq)) trans_sq = sq
  end subroutine compute_negf_transmission

  pure function potential_fraction(cfg, ix, i) result(u)
    ! Electron potential energy at site i of cell ix, in units of the bias (+1/2 to -1/2).
    ! 'layer': one value per four-atom cell. 'atom': linear in the actual atomic position.
    type(sim_config_t), intent(in) :: cfg
    integer, intent(in) :: ix, i
    real(dp) :: u
    ! Distance from the cell edge in units of the cell length 3*a_cc, with the
    ! edges midway along the bonds that join neighboring cells.
    real(dp), parameter :: X_ATOM(4) = [0.25_dp, 1.25_dp, 1.75_dp, 2.75_dp] / 3.0_dp

    if (cfg%negf_ramp == 'atom') then
      u = 0.5_dp - (ix - 1 + X_ATOM(i)) / cfg%negf_nx_dev
    else
      u = 0.5_dp - (ix - 0.5_dp) / cfg%negf_nx_dev
    end if
  end function potential_fraction

  function landauer_current(cfg, egrid, trans, vbias) result(current_a)
    ! Landauer-Buttiker finite-bias current:
    !   I(V) = (2e/h) * int T(E) * [f_L(E) - f_R(E)] dE
    ! with mu_L = +eV/2, mu_R = -eV/2, dE in eV -> (2e/h)*(1 eV) = G0_SI * 1 V (in Amperes)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in)  :: egrid(cfg%negf_ne), trans(cfg%negf_ne)
    real(dp), intent(in) :: vbias
    real(dp) :: current_a

    integer :: ie, ne
    real(dp) :: de, kbt, mu_l, mu_r, f_l, f_r, arg_l, arg_r, integ, wt

    ne  = cfg%negf_ne
    kbt = KB_EV * cfg%temp_k
    de = (cfg%negf_emax - cfg%negf_emin) / (ne - 1)
    mu_l =  0.5_dp * vbias
    mu_r = -0.5_dp * vbias
    integ = 0.0_dp
    do ie = 1, ne
      arg_l = max(-100.0_dp, min(100.0_dp, (egrid(ie) - mu_l) / kbt))
      arg_r = max(-100.0_dp, min(100.0_dp, (egrid(ie) - mu_r) / kbt))
      f_l = 1.0_dp / (1.0_dp + exp(arg_l))
      f_r = 1.0_dp / (1.0_dp + exp(arg_r))
      wt = 1.0_dp
      if (ie == 1 .or. ie == ne) wt = 0.5_dp
      integ = integ + wt * trans(ie) * (f_l - f_r) * de
    end do
    current_a = G0_SI * integ
  end function landauer_current

  subroutine run_negf_transport(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp), allocatable :: egrid(:), trans(:), biased(:)
    real(dp) :: v, dv, current, fixed
    real(dp) :: aspect_ratio, g_si, g_g0, sig_si, sig_e2h
    integer :: ie, iv, iunit, nx, spectra
    character(len=256) :: fname, fname_cond, fname_iv

    if (cfg%negf_ne < 2 .or. cfg%negf_nv < 1 .or. cfg%negf_nky < 1 .or. cfg%negf_nx_dev < 1 &
        .or. cfg%negf_eta <= 0 .or. cfg%temp_k <= 0 .or. cfg%negf_emax <= cfg%negf_emin) &
        error stop 'Invalid NEGF grid, temperature or broadening'
    if (cfg%task_mode == 'channel') then
      call run_channel(cfg)
      return
    end if
    allocate(egrid(cfg%negf_ne), trans(cfg%negf_ne))
    call compute_negf_transmission(cfg, 0.0_dp, egrid, trans)
    dv = (cfg%negf_vmax - cfg%negf_vmin) / max(1, cfg%negf_nv - 1)
    if (cfg%task_mode == 'bias') then
      allocate(biased(cfg%negf_ne))
      open(newunit=spectra, file=trim(cfg%out_prefix)//'_bias_trans.dat', status='replace', action='write')
      open(newunit=iunit, file=trim(cfg%out_prefix)//'_bias_iv.dat', status='replace', action='write')
      write(spectra, '(A)') '# V(V) E(eV) T(E,V) T(E,0)'
      write(iunit, '(A)') '# V(V) I_ramp(uA) I_fixed(uA)'
      do iv = 1, cfg%negf_nv
        v = cfg%negf_vmin + (iv - 1) * dv
        call compute_negf_transmission(cfg, v, egrid, biased)
        current = landauer_current(cfg, egrid, biased, v)
        fixed = landauer_current(cfg, egrid, trans, v)
        write(iunit, '(3ES23.14)') v, current * 1e6_dp, fixed * 1e6_dp
        do ie = 1, cfg%negf_ne
          write(spectra, '(4ES23.14)') v, egrid(ie), biased(ie), trans(ie)
        end do
      end do
      close(spectra)
      close(iunit)
      return
    end if

    fname = trim(cfg%out_prefix) // '_negf_trans.dat'
    open(newunit=iunit, file=trim(fname), status='replace', action='write')
    write(iunit, '(A)') '# E(eV)  T(E)'
    do ie = 1, cfg%negf_ne
      write(iunit, '(F12.6, ES16.6)') egrid(ie), trans(ie)
    end do
    close(iunit)
    if (cfg%task_mode == 'probe') return

    ! Conductance G(E) = (2e^2/h) * T(E) per unit cell width W = a_lat
    ! Effective 2D conductivity sigma_NEGF(E) = G(E) * (L_dev / W) = G(E) * (nx * sqrt(3))
    nx = cfg%negf_nx_dev
    aspect_ratio = real(nx, dp) * sqrt(3.0_dp)

    fname_cond = trim(cfg%out_prefix) // '_negf_cond.dat'
    open(newunit=iunit, file=trim(fname_cond), status='replace', action='write')
    write(iunit, '(A)') '# E(eV)  T(E)  G(S)  G(G0)  sigma_eff(S)  sigma_eff(e^2/h)'
    do ie = 1, cfg%negf_ne
      g_g0    = trans(ie)
      g_si    = g_g0 * G0_SI
      sig_si  = g_si * aspect_ratio
      sig_e2h = 2.0_dp * g_g0 * aspect_ratio
      write(iunit, '(F12.6, 5ES16.6)') egrid(ie), trans(ie), g_si, g_g0, sig_si, sig_e2h
    end do
    close(iunit)

    fname_iv = trim(cfg%out_prefix) // '_negf_iv.dat'
    open(newunit=iunit, file=trim(fname_iv), status='replace', action='write')
    write(iunit, '(A)') '# V(V)  I(A)  I(uA)'
    do iv = 1, cfg%negf_nv
      v = cfg%negf_vmin + (iv - 1) * dv
      current = landauer_current(cfg, egrid, trans, v)
      write(iunit, '(F12.6, 2ES16.6)') v, current, current * 1.0e6_dp
    end do
    close(iunit)

    print '(A,A)', 'NEGF transmission written: ', trim(fname)
    print '(A,A)', 'NEGF conductance written : ', trim(fname_cond)
    print '(A,A)', 'NEGF I-V curve written   : ', trim(fname_iv)
    print '(A,F12.6)', '  max T = ', maxval(trans)
    print '(A,ES12.4,A)', '  sigma_eff(max) = ', maxval(trans) * G0_SI * aspect_ratio, ' S'
    print '(A,ES18.10)', '  Fixed I(0.50 V) in uA: ', landauer_current(cfg, egrid, trans, 0.5_dp) * 1e6_dp
  end subroutine run_negf_transport

  subroutine run_channel(cfg)
    ! Spectrum of one channel at bias negf_vmax: <T>, G*L/W and the Fano factor
    ! F = sum_k T(1-T) / sum_k T, which separates tunneling from ballistic modes.
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: egrid(cfg%negf_ne), trans(cfg%negf_ne), trans_sq(cfg%negf_ne), fano
    integer :: ie, iunit

    call compute_negf_transmission(cfg, cfg%negf_vmax, egrid, trans, trans_sq)
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_channel.dat', status='replace', action='write')
    write(iunit, '(A)') '# E(eV)  T  GL/W(e^2/h)  Fano'
    do ie = 1, cfg%negf_ne
      ! The Fano factor is undefined without transmission; -1 marks that case.
      fano = -1.0_dp
      if (trans(ie) > 0.0_dp) fano = 1.0_dp - trans_sq(ie) / trans(ie)
      write(iunit, '(F14.8, 3ES21.10E3)') egrid(ie), trans(ie), &
        2.0_dp * trans(ie) * sqrt(3.0_dp) * cfg%negf_nx_dev, fano
    end do
    close(iunit)
  end subroutine run_channel

end module tb_negf
