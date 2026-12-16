module tb_negf
  use tb_params, only: dp, PI, G0_SI, KB_EV, E_CHARGE, sim_config_t
  use tb_linalg, only: cmat_inv
  use tb_model,  only: graphene_orth_cell_matrices
  implicit none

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
      if (err < 1.0e-12_dp) exit
    end do

    call cmat_inv(4, zI - eps_s, g_surf)
  end subroutine surface_gf_lopez_sancho

  subroutine compute_negf_transmission(cfg, egrid, trans)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(out) :: egrid(cfg%negf_ne), trans(cfg%negf_ne)

    integer :: ne, nky, nx, ndim, ie, iky, ix, i0, j0, i
    real(dp) :: de, e0, ky_red, t_ky
    complex(dp) :: z, iu
    complex(dp) :: H00(4, 4), H01(4, 4), H10(4, 4)
    complex(dp) :: gs_L(4, 4), gs_R(4, 4), sig_L(4, 4), sig_R(4, 4)
    complex(dp) :: gam_L(4, 4), gam_R(4, 4)
    complex(dp), allocatable :: H_dev(:, :), M(:, :), G_dev(:, :)
    complex(dp) :: G_1N(4, 4), T_mat(4, 4)

    iu = cmplx(0.0_dp, 1.0_dp, dp)
    ne  = cfg%negf_ne
    nky = cfg%negf_nky
    nx  = max(1, cfg%negf_nx_dev)
    ndim = 4 * nx

    if (ne > 1) then
      de = (cfg%negf_emax - cfg%negf_emin) / real(ne - 1, dp)
    else
      de = 0.0_dp
    end if
    do ie = 1, ne
      egrid(ie) = cfg%negf_emin + real(ie - 1, dp) * de
    end do

    trans = 0.0_dp

    !$omp parallel do default(shared) &
    !$omp private(ie, iky, ix, i0, j0, i, e0, ky_red, z, H00, H01, H10, gs_L, gs_R, &
    !$omp         sig_L, sig_R, gam_L, gam_R, H_dev, M, G_dev, G_1N, T_mat, t_ky) &
    !$omp schedule(dynamic, 4)
    do ie = 1, ne
      allocate(H_dev(ndim, ndim), M(ndim, ndim), G_dev(ndim, ndim))
      e0 = egrid(ie)
      z  = cmplx(e0, cfg%negf_eta, dp)
      t_ky = 0.0_dp

      do iky = 1, nky
        ky_red = real(iky - 1, dp) / real(nky, dp)
        call graphene_orth_cell_matrices(ky_red, cfg, H00, H01)
        H10 = conjg(transpose(H01))

        ! Left lead extends to -x: surface couples to left via H10
        call surface_gf_lopez_sancho(z, H00, H10, gs_L)
        sig_L = matmul(H10, matmul(gs_L, H01))

        ! Right lead extends to +x: surface couples to right via H01
        call surface_gf_lopez_sancho(z, H00, H01, gs_R)
        sig_R = matmul(H01, matmul(gs_R, H10))

        gam_L = iu * (sig_L - conjg(transpose(sig_L)))
        gam_R = iu * (sig_R - conjg(transpose(sig_R)))

        ! Assemble central scattering region H_dev
        H_dev = cmplx(0.0_dp, 0.0_dp, dp)
        do ix = 1, nx
          i0 = 4 * (ix - 1) + 1
          H_dev(i0:i0+3, i0:i0+3) = H00
          if (ix < nx) then
            j0 = 4 * ix + 1
            H_dev(i0:i0+3, j0:j0+3) = H01
            H_dev(j0:j0+3, i0:i0+3) = H10
          end if
        end do

        M = -H_dev
        do i = 1, ndim
          M(i, i) = M(i, i) + z
        end do
        M(1:4, 1:4) = M(1:4, 1:4) - sig_L
        M(ndim-3:ndim, ndim-3:ndim) = M(ndim-3:ndim, ndim-3:ndim) - sig_R

        call cmat_inv(ndim, M, G_dev)

        ! Fisher-Lee: since gam_L is nonzero only on 1:4 and gam_R only on ndim-3:ndim,
        ! Tr[gam_L G^R gam_R G^A] simplifies to Tr[gam_L G_{1N}^R gam_R (G_{1N}^R)^dagger]
        G_1N  = G_dev(1:4, ndim-3:ndim)
        T_mat = matmul(gam_L, matmul(G_1N, matmul(gam_R, conjg(transpose(G_1N)))))
        do i = 1, 4
          t_ky = t_ky + real(T_mat(i, i), dp)
        end do
      end do

      trans(ie) = t_ky / real(nky, dp)
      deallocate(H_dev, M, G_dev)
    end do
    !$omp end parallel do
  end subroutine compute_negf_transmission

  subroutine compute_landauer_iv(cfg, egrid, trans, vgrid, current_a)
    ! Landauer-Buttiker finite-bias current:
    !   I(V) = (2e/h) * int T(E) * [f_L(E) - f_R(E)] dE
    ! with mu_L = +eV/2, mu_R = -eV/2, dE in eV -> (2e/h)*(1 eV) = G0_SI * 1 V (in Amperes)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in)  :: egrid(cfg%negf_ne), trans(cfg%negf_ne)
    real(dp), intent(out) :: vgrid(cfg%negf_nv), current_a(cfg%negf_nv)

    integer :: iv, ie, nv, ne
    real(dp) :: dv, de, vbias, kbt, mu_l, mu_r, f_l, f_r, arg_l, arg_r, integ, wt

    nv  = cfg%negf_nv
    ne  = cfg%negf_ne
    kbt = max(1.0e-6_dp, KB_EV * cfg%temp_k)
    de  = (cfg%negf_emax - cfg%negf_emin) / real(max(1, ne - 1), dp)
    dv  = (cfg%negf_vmax - cfg%negf_vmin) / real(max(1, nv - 1), dp)

    do iv = 1, nv
      vbias = cfg%negf_vmin + real(iv - 1, dp) * dv
      vgrid(iv) = vbias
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

      current_a(iv) = G0_SI * integ
    end do
  end subroutine compute_landauer_iv

  subroutine run_negf_transport(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp), allocatable :: egrid(:), trans(:), vgrid(:), current_a(:)
    real(dp) :: aspect_ratio, g_si, g_g0, sig_si, sig_e2h
    integer :: ie, iv, iunit, nx
    character(len=256) :: fname, fname_cond, fname_iv

    allocate(egrid(cfg%negf_ne), trans(cfg%negf_ne))
    allocate(vgrid(cfg%negf_nv), current_a(cfg%negf_nv))
    call compute_negf_transmission(cfg, egrid, trans)
    call compute_landauer_iv(cfg, egrid, trans, vgrid, current_a)

    fname = trim(cfg%out_prefix) // '_negf_trans.dat'
    open(newunit=iunit, file=trim(fname), status='replace', action='write')
    write(iunit, '(A)') '# E(eV)  T(E)'
    do ie = 1, cfg%negf_ne
      write(iunit, '(F12.6, ES16.6)') egrid(ie), trans(ie)
    end do
    close(iunit)

    ! Conductance G(E) = (2e^2/h) * T(E) per unit cell width W = a_lat
    ! Effective 2D conductivity sigma_NEGF(E) = G(E) * (L_dev / W) = G(E) * (nx * sqrt(3))
    nx = max(1, cfg%negf_nx_dev)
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
      write(iunit, '(F12.6, 2ES16.6)') vgrid(iv), current_a(iv), current_a(iv) * 1.0e6_dp
    end do
    close(iunit)

    print '(A,A)', 'NEGF transmission written: ', trim(fname)
    print '(A,A)', 'NEGF conductance written : ', trim(fname_cond)
    print '(A,A)', 'NEGF I-V curve written   : ', trim(fname_iv)
    print '(A,F12.6,A,F12.6)', '  T(E=0) = ', trans((cfg%negf_ne + 1) / 2), '  max T = ', maxval(trans)
    print '(A,ES12.4,A)', '  sigma_eff(max) = ', maxval(trans) * G0_SI * aspect_ratio, ' S'
    print '(A,F10.4,A,F10.4,A)', '  I(V=0.5V) = ', current_a(minloc(abs(vgrid - 0.5_dp), 1))*1e6_dp, &
         ' uA,  I(V=2.0V) = ', current_a(cfg%negf_nv)*1e6_dp, ' uA'
    deallocate(egrid, trans, vgrid, current_a)
  end subroutine run_negf_transport

end module tb_negf
