module tb_negf
  use tb_params, only: dp, G0_SI, KB_EV, sim_config_t
  use ieee_arithmetic, only: ieee_is_finite
  use tb_linalg, only: cmat_inv
  use tb_model,  only: graphene_orth_cell_matrices
  implicit none
  private
  public :: run_negf_transport, verify_recursion, potential_fraction, fermi_window, run_resolved
  public :: compute_negf_transmission, channel_transmission, landauer_current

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

    integer :: ne, nky, ie, iky
    real(dp) :: de, ky_red, t_ky, t_sum, t2_sum, wt
    real(dp) :: sq(cfg%negf_ne)

    ne  = cfg%negf_ne
    nky = cfg%negf_nky
    de = (cfg%negf_emax - cfg%negf_emin) / real(max(1, ne - 1), dp)
    do ie = 1, ne
      egrid(ie) = cfg%negf_emin + real(ie - 1, dp) * de
    end do

    !$omp parallel do default(shared) private(ie, iky, ky_red, t_ky, t_sum, t2_sum, wt) schedule(dynamic, 1)
    do ie = 1, ne
      t_sum = 0.0_dp
      t2_sum = 0.0_dp
      ! Time reversal gives T(ky) = T(-ky), so sum half the zone with weight 2.
      do iky = 0, nky / 2
        wt = 2.0_dp
        if (iky == 0 .or. 2 * iky == nky) wt = 1.0_dp
        ky_red = real(iky, dp) / real(nky, dp)
        t_ky = channel_transmission(cfg, egrid(ie), ky_red, bias)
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

  function channel_transmission(cfg, energy, ky_red, bias, full_inverse) result(t_ky)
    ! Fisher-Lee transmission at one energy and transverse wavevector.
    ! full_inverse = .true. inverts the whole device matrix instead of using the
    ! recursion; it is slower and serves only to test the recursion.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: energy, ky_red, bias
    logical, intent(in), optional :: full_inverse
    real(dp) :: t_ky

    integer :: nx, ix, i, k
    logical :: full
    complex(dp) :: z, iu
    complex(dp) :: H00(4, 4), H01(4, 4), H10(4, 4)
    complex(dp) :: gs_L(4, 4), gs_R(4, 4), sig_L(4, 4), sig_R(4, 4)
    complex(dp) :: gam_L(4, 4), gam_R(4, 4)
    complex(dp) :: M(4, 4), g_i(4, 4), G_1N(4, 4), T_mat(4, 4)
    complex(dp), allocatable :: M_dev(:, :), G_dev(:, :)

    full = .false.
    if (present(full_inverse)) full = full_inverse
    iu = cmplx(0.0_dp, 1.0_dp, dp)
    z  = cmplx(energy, cfg%negf_eta, dp)
    nx = cfg%negf_nx_dev
    call graphene_orth_cell_matrices(ky_red, cfg, H00, H01)
    H10 = conjg(transpose(H01))

    ! Lead bands follow the bias; negf_lead_shift < 0 dopes both leads n-type.
    call surface_gf_lopez_sancho(z - bias/2 - cfg%negf_lead_shift, H00, H10, gs_L)
    sig_L = matmul(H10, matmul(gs_L, H01))
    call surface_gf_lopez_sancho(z + bias/2 - cfg%negf_lead_shift, H00, H01, gs_R)
    sig_R = matmul(H01, matmul(gs_R, H10))

    gam_L = iu * (sig_L - conjg(transpose(sig_L)))
    gam_R = iu * (sig_R - conjg(transpose(sig_R)))

    k = merge(4*nx, 0, full)
    allocate(M_dev(k, k))
    M_dev = cmplx(0.0_dp, 0.0_dp, dp)

    ! Recursive Green function: add one cell at a time, keeping only G_{1,ix}.
    do ix = 1, nx
      M = -H00
      do i = 1, 4
        M(i, i) = M(i, i) + z - bias * potential_fraction(cfg, ix, i)
      end do
      if (ix == 1) M = M - sig_L
      if (ix > 1 .and. .not. full) M = M - matmul(H10, matmul(g_i, H01))
      if (ix == nx) M = M - sig_R
      if (full) then
        k = 4 * (ix - 1)
        M_dev(k+1:k+4, k+1:k+4) = M
        if (ix < nx) then
          M_dev(k+1:k+4, k+5:k+8) = -H01
          M_dev(k+5:k+8, k+1:k+4) = -H10
        end if
        cycle
      end if
      call cmat_inv(4, M, g_i)
      if (ix == 1) then
        G_1N = g_i
      else
        G_1N = matmul(G_1N, matmul(H01, g_i))
      end if
    end do
    if (full) then
      allocate(G_dev(4*nx, 4*nx))
      call cmat_inv(4*nx, M_dev, G_dev)
      G_1N = G_dev(1:4, 4*nx-3:4*nx)
    end if

    ! Fisher-Lee: Tr[gam_L G_1N gam_R G_1N^dagger]
    T_mat = matmul(gam_L, matmul(G_1N, matmul(gam_R, conjg(transpose(G_1N)))))
    t_ky = 0.0_dp
    do i = 1, 4
      t_ky = t_ky + real(T_mat(i, i), dp)
    end do
  end function channel_transmission

  subroutine verify_recursion(cfg)
    ! Compare the recursion with full matrix inversion for undoped and doped leads,
    ! without and with bias, over a grid of energies and transverse wavevectors.
    type(sim_config_t), intent(in) :: cfg
    type(sim_config_t) :: test
    real(dp), parameter :: SHIFTS(2) = [0.0_dp, -1.0_dp], BIASES(3) = [0.0_dp, 1.5_dp, -1.5_dp]
    real(dp) :: energy, ky_red, a, b, err, t_max
    integer :: is, iv, ie, iky, n

    test = cfg
    err = 0.0_dp
    t_max = 0.0_dp
    n = 0
    do is = 1, size(SHIFTS)
      test%negf_lead_shift = SHIFTS(is)
      do iv = 1, size(BIASES)
        do ie = 0, 20
          energy = -2.0_dp + 0.2_dp * ie
          do iky = 0, 20
            ky_red = iky / 40.0_dp
            a = channel_transmission(test, energy, ky_red, BIASES(iv))
            b = channel_transmission(test, energy, ky_red, BIASES(iv), full_inverse=.true.)
            err = max(err, abs(a - b))
            t_max = max(t_max, b)
            n = n + 1
          end do
        end do
      end do
    end do
    print '(A,I0,A,F6.3)', 'Recursion vs full inversion: ', n, ' transmissions, largest T = ', t_max
    print '(A,ES10.2)', '  largest difference = ', err
    if (.not. err < 1.0e-10_dp) error stop 'Recursion and full inversion disagree'
    print '(A)', 'PASS: recursive Green function verified.'
  end subroutine verify_recursion

  pure function potential_fraction(cfg, ix, i) result(u)
    ! Electron potential energy at site i of cell ix, in units of the bias (+1/2 to -1/2).
    ! 'layer': one value per four-atom cell. Otherwise linear in the actual atomic position.
    type(sim_config_t), intent(in) :: cfg
    integer, intent(in) :: ix, i
    real(dp) :: u
    ! Distance from the cell edge in units of the cell length 3*a_cc, with the
    ! edges midway along the bonds that join neighboring cells.
    real(dp), parameter :: X_ATOM(4) = [0.25_dp, 1.25_dp, 1.75_dp, 2.75_dp] / 3.0_dp

    if (cfg%negf_ramp == 'layer') then
      u = 0.5_dp - (ix - 0.5_dp) / cfg%negf_nx_dev
    else
      u = 0.5_dp - (ix - 1 + X_ATOM(i)) / cfg%negf_nx_dev
    end if
  end function potential_fraction

  pure function fermi_window(energy, v, kt) result(df)
    ! f_L - f_R written without subtracting nearly equal numbers.
    real(dp), intent(in) :: energy, v, kt
    real(dp) :: df
    real(dp) :: a, h, top
    ! sinh(h) / (cosh(a) + cosh(h)), scaled by exp(-top) so that no term overflows.
    a = abs(energy) / kt
    h = 0.5_dp * abs(v) / kt
    top = max(a, h)
    df = sign(1.0_dp, v) * (exp(h - top) - exp(-h - top)) &
         / (exp(a - top) + exp(-a - top) + exp(h - top) + exp(-h - top))
  end function fermi_window

  function landauer_current(cfg, egrid, trans, vbias) result(current_a)
    ! Landauer-Buttiker finite-bias current:
    !   I(V) = (2e/h) * int T(E) * [f_L(E) - f_R(E)] dE
    ! with mu_L = +eV/2, mu_R = -eV/2, dE in eV -> (2e/h)*(1 eV) = G0_SI * 1 V (in Amperes)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in)  :: egrid(cfg%negf_ne), trans(cfg%negf_ne)
    real(dp), intent(in) :: vbias
    real(dp) :: current_a

    integer :: ie, ne
    real(dp) :: de, kbt, integ, wt

    ne  = cfg%negf_ne
    kbt = KB_EV * cfg%temp_k
    de = (cfg%negf_emax - cfg%negf_emin) / (ne - 1)
    integ = 0.0_dp
    do ie = 1, ne
      wt = 1.0_dp
      if (ie == 1 .or. ie == ne) wt = 0.5_dp
      integ = integ + wt * trans(ie) * fermi_window(egrid(ie), vbias, kbt) * de
    end do
    current_a = G0_SI * integ
  end function landauer_current

  subroutine run_negf_transport(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp), allocatable :: egrid(:), trans(:), biased(:)
    real(dp) :: v, dv, current, fixed, window
    real(dp) :: aspect_ratio, g_si, g_g0, sig_si, sig_e2h
    integer :: ie, iv, iunit, nx, spectra
    character(len=600) :: fname, fname_cond, fname_iv

    if (cfg%task_mode == 'channel') then
      call run_channel(cfg)
      return
    end if
    if (cfg%task_mode /= 'probe') call require_current_window(cfg)
    allocate(egrid(cfg%negf_ne), trans(cfg%negf_ne))
    call compute_negf_transmission(cfg, 0.0_dp, egrid, trans)
    dv = (cfg%negf_vmax - cfg%negf_vmin) / max(1, cfg%negf_nv - 1)
    if (cfg%task_mode == 'bias') then
      allocate(biased(cfg%negf_ne))
      current = 0.0_dp
      fixed = 0.0_dp
      open(newunit=spectra, file=trim(cfg%out_prefix)//'_bias_trans.dat', status='replace', action='write')
      open(newunit=iunit, file=trim(cfg%out_prefix)//'_bias_iv.dat', status='replace', action='write')
      write(spectra, '(A)') '# V(V) E(eV) T(E,V) T(E,0)'
      write(iunit, '(A)') '# V(V) I_ramp(uA) I_fixed(uA)'
      do iv = 1, cfg%negf_nv
        v = cfg%negf_vmin + (iv - 1) * dv
        ! Just above threshold the interband window is far narrower than kT.
        window = abs(v) - abs(cfg%gap_delta)
        if (window > 0.0_dp .and. egrid(2) - egrid(1) > 0.25_dp * window) print '(A,F8.4,A,F8.4,A)', &
          'WARNING: at V = ', v, ' V the interband window is only ', window, &
          " eV wide; refine negf_ne or use task 'exact'"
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
      print '(A,A)', 'Written: ', trim(cfg%out_prefix)//'_bias_iv.dat and _bias_trans.dat'
      print '(A,F7.3,A,2ES14.5,A)', '  at V = ', v, ' V, ramp / fixed current: ', current*1e6_dp, fixed*1e6_dp, ' uA'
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

  subroutine require_current_window(cfg)
    ! The Landauer integral needs the bias window, the band edges of both leads
    ! (which move by V/2 in the ramp) and the thermal tails beyond them. Below
    ! threshold those tails carry the whole current of a gapped device. A narrower
    ! grid would return a plausible but wrong current.
    type(sim_config_t), intent(in) :: cfg
    real(dp), parameter :: TAIL_KT = 10.0_dp
    real(dp) :: reach, step

    if (cfg%negf_ne < 2) error stop 'Currents need at least two energies'
    step = (cfg%negf_emax - cfg%negf_emin) / (cfg%negf_ne - 1)
    if (step > KB_EV * cfg%temp_k) print '(A,F7.4,A,F7.4,A)', 'WARNING: the energy step ', step, &
      ' eV exceeds kT = ', KB_EV * cfg%temp_k, ' eV; currents may be wrong, increase negf_ne'
    reach = 0.5_dp * (max(abs(cfg%negf_vmin), abs(cfg%negf_vmax)) + abs(cfg%gap_delta)) &
            + TAIL_KT * KB_EV * cfg%temp_k
    if (cfg%negf_emin > -reach .or. cfg%negf_emax < reach) then
      print '(A,F8.4,A)', 'Error: the current integral needs energies from -E to E with E = ', reach, ' eV or more'
      error stop 'negf_emin and negf_emax do not cover the bias window and band edges'
    end if
  end subroutine require_current_window

  subroutine run_channel(cfg)
    ! Spectrum of one channel at bias negf_bias: <T>, 2*T*L/W and the Fano factor
    ! F = sum_k T(1-T) / sum_k T, which separates tunneling from ballistic modes.
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: egrid(cfg%negf_ne), trans(cfg%negf_ne), trans_sq(cfg%negf_ne), fano
    integer :: ie, iunit, mid
    character(len=12) :: label

    call compute_negf_transmission(cfg, cfg%negf_bias, egrid, trans, trans_sq)
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_channel.dat', status='replace', action='write')
    ! 2*T*L/W is the sheet conductivity GL/W at zero bias only. At finite bias
    ! dI/dV also contains the change of T with V.
    label = 'GL/W'
    if (abs(cfg%negf_bias) > 0.0_dp) label = '2T(E,V)L/W'
    write(iunit, '(3A)') '# E(eV)  T  ', trim(label), '(e^2/h)  Fano'
    do ie = 1, cfg%negf_ne
      ! The Fano factor is undefined without transmission; -1 marks that case.
      fano = -1.0_dp
      if (trans(ie) > 0.0_dp) fano = 1.0_dp - trans_sq(ie) / trans(ie)
      write(iunit, '(F14.8, 3ES21.10E3)') egrid(ie), trans(ie), &
        2.0_dp * trans(ie) * sqrt(3.0_dp) * cfg%negf_nx_dev, fano
    end do
    close(iunit)
    mid = (cfg%negf_ne + 1) / 2
    print '(A,A)', 'Written: ', trim(cfg%out_prefix)//'_channel.dat'
    print '(A,F8.4,A,F7.3,3A,2ES14.5)', '  at E = ', egrid(mid), ' eV, V = ', cfg%negf_bias, &
      ' V, T and ', trim(label), ' (e^2/h): ', trans(mid), &
      2.0_dp * trans(mid) * sqrt(3.0_dp) * cfg%negf_nx_dev
  end subroutine run_channel

  subroutine run_resolved(cfg)
    ! Keep each transverse mode before the channel average; omit the periodic endpoint.
    type(sim_config_t), intent(in) :: cfg
    integer :: iunit, ik
    real(dp) :: ky
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_resolved.dat', status='replace', action='write')
    write(iunit, '(A,F9.5,A,F9.5,A)') '# ky*a/(2*pi) T(E,V,ky) at E = ', cfg%negf_emin, ' eV, V = ', cfg%negf_bias, ' V'
    do ik = 0, cfg%negf_nky - 1
      ky = real(ik, dp) / cfg%negf_nky
      write(iunit, '(2ES22.12E3)') ky, channel_transmission(cfg, cfg%negf_emin, ky, cfg%negf_bias)
    end do
    close(iunit)
    print '(A,A)', 'Written: ', trim(cfg%out_prefix)//'_resolved.dat'
  end subroutine run_resolved

end module tb_negf
