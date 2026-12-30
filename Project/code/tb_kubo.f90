module tb_kubo
  use tb_params, only: dp, PI, E_CHARGE, H_PLANCK, sim_config_t
  use tb_linalg, only: herm2_eigh
  use tb_model,  only: graphene_lattice_vectors, graphene_hk_and_vel
  implicit none

contains

  subroutine kubo_spectrum(cfg, egrid, sig_xx, sig_yy)
    ! Conductivity in e^2/h on the energy grid of cfg.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(out) :: egrid(cfg%kg_ne), sig_xx(cfg%kg_ne), sig_yy(cfg%kg_ne)

    real(dp) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc
    integer :: ix, iy, ie, nkx, nky, ne, nktot
    real(dp) :: kvec(2), w(2), eta, de, e0, d1, d2, pref_e2h, spacing
    complex(dp) :: H(2, 2), dHx(2, 2), dHy(2, 2), U(2, 2)
    complex(dp) :: Vx(2, 2), Vy(2, 2)
    real(dp) :: vx2(2, 2), vy2(2, 2), c_xx, c_yy

    nkx = cfg%kg_nkx
    nky = cfg%kg_nky
    nktot = nkx * nky
    ne  = cfg%kg_ne
    eta = cfg%kg_eta

    if (ne > 1) then
      de = (cfg%kg_emax - cfg%kg_emin) / real(ne - 1, dp)
    else
      de = 0.0_dp
    end if
    do ie = 1, ne
      egrid(ie) = cfg%kg_emin + real(ie - 1, dp) * de
    end do

    call graphene_lattice_vectors(cfg%a_lat, a1, a2, b1, b2, delta, area_uc)

    ! Neighboring wavevectors differ in energy by up to hbar*v*|b|/n. A narrower
    ! Lorentzian falls between the sampled levels.
    spacing = 0.5_dp * sqrt(3.0_dp) * cfg%a_lat * abs(cfg%t_hop) * norm2(b1) / min(nkx, nky)
    if (spacing > eta) print '(A,ES9.2,A,ES9.2,A)', 'WARNING: kg_eta = ', eta, &
      ' eV is below the level spacing of the mesh, ', spacing, ' eV; increase kg_nkx and kg_nky'

    sig_xx = 0.0_dp
    sig_yy = 0.0_dp

    ! Kubo-Greenwood formula for 2D sheet:
    !   sigma_aa(E) = g_s * (pi * e^2 / hbar) * (1 / (N_k * A_uc)) *
    !                 sum_{k,n,m} |<nk| dH/dka |mk>|^2 * delta(E - e_nk) * delta(E - e_mk)
    ! Note: pi * e^2 / hbar = 2 * pi^2 * (e^2 / h); with spin g_s = 2 -> 4 * pi^2 * (e^2 / h)
    !$omp parallel do default(shared) &
    !$omp private(ix, iy, ie, kvec, H, dHx, dHy, U, w, Vx, Vy, vx2, vy2, e0, d1, d2, c_xx, c_yy) &
    !$omp reduction(+:sig_xx, sig_yy) schedule(dynamic, 4)
    do ix = 1, nkx
      do iy = 1, nky
        kvec = (real(ix - 1, dp) / real(nkx, dp)) * b1 + (real(iy - 1, dp) / real(nky, dp)) * b2
        call graphene_hk_and_vel(kvec, cfg, H, dHx, dHy)
        call herm2_eigh(H, w, U)

        Vx = matmul(conjg(transpose(U)), matmul(dHx, U))
        Vy = matmul(conjg(transpose(U)), matmul(dHy, U))
        vx2 = real(Vx * conjg(Vx), dp)
        vy2 = real(Vy * conjg(Vy), dp)

        do ie = 1, ne
          e0 = egrid(ie)
          d1 = eta / (PI * ((e0 - w(1))**2 + eta**2))
          d2 = eta / (PI * ((e0 - w(2))**2 + eta**2))

          c_xx = vx2(1, 1) * d1 * d1 + vx2(2, 2) * d2 * d2 + 2.0_dp * vx2(1, 2) * d1 * d2
          c_yy = vy2(1, 1) * d1 * d1 + vy2(2, 2) * d2 * d2 + 2.0_dp * vy2(1, 2) * d1 * d2

          sig_xx(ie) = sig_xx(ie) + c_xx
          sig_yy(ie) = sig_yy(ie) + c_yy
        end do
      end do
    end do
    !$omp end parallel do

    ! g_s = 2 (spin degeneracy), pi * e^2 / hbar = 2 * pi^2 * (e^2/h)
    pref_e2h = 4.0_dp * PI**2 / (real(nktot, dp) * area_uc)
    sig_xx = sig_xx * pref_e2h
    sig_yy = sig_yy * pref_e2h
  end subroutine kubo_spectrum

  subroutine run_kubo_greenwood(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: egrid(cfg%kg_ne), sig_xx(cfg%kg_ne), sig_yy(cfg%kg_ne), e2h_si
    integer :: ie, ne, iunit
    character(len=600) :: fname

    ne = cfg%kg_ne
    e2h_si = E_CHARGE**2 / H_PLANCK
    call kubo_spectrum(cfg, egrid, sig_xx, sig_yy)

    fname = trim(cfg%out_prefix) // '_kubo.dat'
    open(newunit=iunit, file=trim(fname), status='replace', action='write')
    write(iunit, '(A)') '# E(eV)  sigma_xx(S)  sigma_yy(S)  sigma_xx(e^2/h)  sigma_yy(e^2/h)'
    do ie = 1, ne
      write(iunit, '(F12.6, 2ES16.6, 2ES18.9)') egrid(ie), sig_xx(ie) * e2h_si, sig_yy(ie) * e2h_si, sig_xx(ie), sig_yy(ie)
    end do
    close(iunit)

    print '(A,A)', 'Kubo-Greenwood written: ', trim(fname)
    print '(A,2ES14.6,A)', '  at mid-grid (e^2/h) : ', sig_xx((ne + 1) / 2), sig_yy((ne + 1) / 2), ' e^2/h'
    print '(A,2ES12.4,A)', '  max sigma (S)       : ', maxval(sig_xx) * e2h_si, maxval(sig_yy) * e2h_si, ' S'
  end subroutine run_kubo_greenwood

end module tb_kubo
