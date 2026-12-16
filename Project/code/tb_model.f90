module tb_model
  use tb_params, only: dp, PI, sim_config_t
  use tb_linalg, only: herm2_eigh
  implicit none

contains

  subroutine graphene_lattice_vectors(a_lat, a1, a2, b1, b2, delta, area_uc)
    real(dp), intent(in)  :: a_lat
    real(dp), intent(out) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc
    real(dp) :: s3

    s3 = sqrt(3.0_dp)
    a1 = [a_lat, 0.0_dp]
    a2 = [-0.5_dp * a_lat, 0.5_dp * s3 * a_lat]
    area_uc = abs(a1(1) * a2(2) - a1(2) * a2(1))

    ! Reciprocal vectors satisfying a_i . b_j = 2*pi*delta_ij
    b1 = (2.0_dp * PI / a_lat) * [1.0_dp, 1.0_dp / s3]
    b2 = (2.0_dp * PI / a_lat) * [0.0_dp, 2.0_dp / s3]

    ! Nearest-neighbor vectors from A to B
    delta(:, 1) = a_lat * [-0.5_dp,  1.0_dp / (2.0_dp * s3)]
    delta(:, 2) = a_lat * [ 0.5_dp,  1.0_dp / (2.0_dp * s3)]
    delta(:, 3) = a_lat * [ 0.0_dp, -1.0_dp / s3]
  end subroutine graphene_lattice_vectors

  subroutine graphene_hk_and_vel(kvec, cfg, H, dH_dkx, dH_dky)
    ! Constructs 2x2 H(k) and dH/dk_x, dH/dk_y (units: eV and eV*Angstrom).
    real(dp), intent(in) :: kvec(2)
    type(sim_config_t), intent(in) :: cfg
    complex(dp), intent(out) :: H(2, 2), dH_dkx(2, 2), dH_dky(2, 2)

    real(dp) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc, phase
    complex(dp) :: fk, dfx, dfy, ep, iu
    integer :: j

    iu = cmplx(0.0_dp, 1.0_dp, dp)
    call graphene_lattice_vectors(cfg%a_lat, a1, a2, b1, b2, delta, area_uc)

    fk  = cmplx(0.0_dp, 0.0_dp, dp)
    dfx = cmplx(0.0_dp, 0.0_dp, dp)
    dfy = cmplx(0.0_dp, 0.0_dp, dp)
    do j = 1, 3
      phase = kvec(1) * delta(1, j) + kvec(2) * delta(2, j)
      ep = exp(iu * phase)
      fk  = fk  + ep
      dfx = dfx + iu * delta(1, j) * ep
      dfy = dfy + iu * delta(2, j) * ep
    end do

    H = cmplx(0.0_dp, 0.0_dp, dp)
    H(1, 1) = cmplx( 0.5_dp * cfg%gap_delta, 0.0_dp, dp)
    H(2, 2) = cmplx(-0.5_dp * cfg%gap_delta, 0.0_dp, dp)
    H(1, 2) = cfg%t_hop * fk
    H(2, 1) = conjg(H(1, 2))

    dH_dkx = cmplx(0.0_dp, 0.0_dp, dp)
    dH_dkx(1, 2) = cfg%t_hop * dfx
    dH_dkx(2, 1) = conjg(dH_dkx(1, 2))

    dH_dky = cmplx(0.0_dp, 0.0_dp, dp)
    dH_dky(1, 2) = cfg%t_hop * dfy
    dH_dky(2, 1) = conjg(dH_dky(1, 2))
  end subroutine graphene_hk_and_vel

  subroutine graphene_orth_cell_matrices(ky_red, cfg, H00, H01)
    ! Builds 4-atom orthogonal graphene cell along x (armchair transport along x,
    ! periodic along y with reduced wavevector ky_red in [0, 1)).
    ! Orbital order in 4-atom cell: 1(A1), 2(B1), 3(A2), 4(B2)
    ! Lattice lengths: Lx = sqrt(3)*a_lat, Ly = a_lat (wait: for armchair along x:
    ! let's use standard 4-atom rectangular cell: Lx = a_lat (zigzag along x, 2 chains?):
    ! Actually, 4-atom rectangular graphene unit cell with transport along x (armchair):
    !   Lx = sqrt(3)*a_lat, Ly = a_lat.
    !   1(A1) at (0, 0), 2(B1) at (a_cc, 0) = (a/(2*s3)*2, 0)? Wait:
    !   Exact 4-atom rectangular cell:
    !     a_cc = a_lat / sqrt(3), Lx = 3*a_cc = sqrt(3)*a_lat, Ly = a_lat.
    !     Atom 1 (A): (0, 0)
    !     Atom 2 (B): (a_cc, 0)
    !     Atom 3 (A): (1.5*a_cc, 0.5*a_lat)
    !     Atom 4 (B): (2.5*a_cc, 0.5*a_lat)
    !   Nearest neighbors (distance a_cc):
    !     - Inside cell (R_x = 0):
    !       1(A) <-> 2(B) [d=(+a_cc, 0)]
    !       2(B) <-> 3(A) [d=(+0.5*a_cc, +0.5*a_lat) at ky=0; and (0.5*a_cc, -0.5*a_lat) -> exp(-i*2pi*ky_red)]
    !       3(A) <-> 4(B) [d=(+a_cc, 0)]
    !     - Next cell (+Lx, R_x = +1) via H01 (from cell 0 to cell +1):
    !       4(B) in cell 0 <-> 1(A) in cell +1 [d=(+0.5*a_cc, +0.5*a_lat) and (+0.5*a_cc, -0.5*a_lat)]
    real(dp), intent(in) :: ky_red
    type(sim_config_t), intent(in) :: cfg
    complex(dp), intent(out) :: H00(4, 4), H01(4, 4)

    real(dp) :: eps_a, eps_b, t
    complex(dp) :: phase_m, iu

    iu = cmplx(0.0_dp, 1.0_dp, dp)
    eps_a =  0.5_dp * cfg%gap_delta
    eps_b = -0.5_dp * cfg%gap_delta
    t     = cfg%t_hop
    phase_m = exp(-iu * 2.0_dp * PI * ky_red)

    H00 = cmplx(0.0_dp, 0.0_dp, dp)
    H00(1, 1) = cmplx(eps_a, 0.0_dp, dp)
    H00(2, 2) = cmplx(eps_b, 0.0_dp, dp)
    H00(3, 3) = cmplx(eps_a, 0.0_dp, dp)
    H00(4, 4) = cmplx(eps_b, 0.0_dp, dp)

    ! 1 <-> 2
    H00(1, 2) = cmplx(t, 0.0_dp, dp)
    H00(2, 1) = cmplx(t, 0.0_dp, dp)
    ! 2 <-> 3 (two bonds across y: 0 and -Ly)
    H00(2, 3) = t * (cmplx(1.0_dp, 0.0_dp, dp) + phase_m)
    H00(3, 2) = conjg(H00(2, 3))
    ! 3 <-> 4
    H00(3, 4) = cmplx(t, 0.0_dp, dp)
    H00(4, 3) = cmplx(t, 0.0_dp, dp)

    ! Coupling from cell 0 to cell +1 (4 in cell 0 -> 1 in cell +1)
    H01 = cmplx(0.0_dp, 0.0_dp, dp)
    H01(4, 1) = t * (cmplx(1.0_dp, 0.0_dp, dp) + conjg(phase_m))
  end subroutine graphene_orth_cell_matrices

  subroutine verify_model(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc
    real(dp) :: k_dirac(2), w(2), dk, herm_err, vel_err
    complex(dp) :: H(2, 2), dHx(2, 2), dHy(2, 2), U(2, 2)
    complex(dp) :: Hp(2, 2), Hm(2, 2), dummy1(2, 2), dummy2(2, 2), dHx_fd(2, 2)
    complex(dp) :: H00(4, 4), H01(4, 4)

    call graphene_lattice_vectors(cfg%a_lat, a1, a2, b1, b2, delta, area_uc)
    ! K point: (1/3)*b1 + (1/3)*b2 -> K.delta = (0, +2pi/3, -2pi/3) => f(K) = 0
    k_dirac = (1.0_dp / 3.0_dp) * b1 + (1.0_dp / 3.0_dp) * b2
    call graphene_hk_and_vel(k_dirac, cfg, H, dHx, dHy)
    call herm2_eigh(H, w, U)
    if (abs((w(2) - w(1)) - abs(cfg%gap_delta)) > 1.0e-10_dp) stop 1

    ! Finite-difference check for dH/dkx at a generic k-point
    dk = 1.0e-6_dp
    call graphene_hk_and_vel([0.37_dp, 0.51_dp], cfg, H, dHx, dHy)
    call graphene_hk_and_vel([0.37_dp + dk, 0.51_dp], cfg, Hp, dummy1, dummy2)
    call graphene_hk_and_vel([0.37_dp - dk, 0.51_dp], cfg, Hm, dummy1, dummy2)
    dHx_fd = (Hp - Hm) / (2.0_dp * dk)
    vel_err = maxval(abs(dHx - dHx_fd))

    ! Check orthogonal 4-atom cell Hermiticity at ky_red = 0.23
    call graphene_orth_cell_matrices(0.23_dp, cfg, H00, H01)
    herm_err = maxval(abs(H00 - conjg(transpose(H00))))

    print '(A,F10.6,A)', 'Unit cell area          : ', area_uc, ' A^2'
    print '(A,2F12.6,A)', 'Dirac K eigenvalues     : ', w(1), w(2), ' eV'
    print '(A,F12.6,A)', 'Band gap at K           : ', w(2) - w(1), ' eV'
    print '(A,ES12.4)', 'Velocity dH/dkx FD err  : ', vel_err
    print '(A,ES12.4)', 'Orth cell H00 Herm err  : ', herm_err

    if (vel_err > 1.0e-8_dp .or. herm_err > 1.0e-14_dp) stop 1
    print '(A)', 'PASS: graphene tight-binding model verified.'
  end subroutine verify_model

end module tb_model
