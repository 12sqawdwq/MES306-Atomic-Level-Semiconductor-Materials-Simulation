module tb_bands
  use tb_params, only: dp, sim_config_t
  use tb_linalg, only: herm2_eigh
  use tb_model,  only: graphene_lattice_vectors, graphene_hk_and_vel
  implicit none
  private
  public :: run_bands, band_path, density_of_states, NPATH
  integer, parameter :: NSEG = 120, NPATH = 3 * NSEG + 1

contains

  subroutine band_path(cfg, path)
    ! Bands along Gamma-M-K-Gamma: distance/|b1|, k1, k2, E_lower, E_upper.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(out) :: path(5, NPATH)
    ! Corners in fractions of b1 and b2.
    real(dp), parameter :: CORNER(2, 4) = reshape([0.0_dp, 0.0_dp, 0.5_dp, 0.0_dp, &
      1.0_dp/3.0_dp, 1.0_dp/3.0_dp, 0.0_dp, 0.0_dp], [2, 4])
    real(dp) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc
    real(dp) :: frac(2), k(2), k_old(2), distance
    integer :: iseg, i

    call graphene_lattice_vectors(cfg%a_lat, a1, a2, b1, b2, delta, area_uc)
    distance = 0.0_dp
    k_old = 0.0_dp
    do i = 0, NPATH - 1
      iseg = min(i / NSEG, 2) + 1
      frac = CORNER(:, iseg) + (CORNER(:, iseg+1) - CORNER(:, iseg)) * real(i - (iseg-1) * NSEG, dp) / NSEG
      k = frac(1) * b1 + frac(2) * b2
      distance = distance + norm2(k - k_old) / norm2(b1)
      k_old = k
      path(:, i + 1) = [distance, frac, levels(cfg, k)]
    end do
  end subroutine band_path

  subroutine density_of_states(cfg, center, dos)
    ! States per eV and primitive cell, both spins: a histogram over the full zone
    ! with kg_ne bins centered from kg_emin to kg_emax and a kg_nkx x kg_nky midpoint mesh.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(out) :: center(cfg%kg_ne), dos(cfg%kg_ne)
    real(dp) :: a1(2), a2(2), b1(2), b2(2), delta(2, 3), area_uc, w(2), width
    integer :: i, ix, iy, n, bin

    if (cfg%kg_ne < 2) error stop 'The density of states needs kg_ne >= 2 energy bins'
    call graphene_lattice_vectors(cfg%a_lat, a1, a2, b1, b2, delta, area_uc)
    width = (cfg%kg_emax - cfg%kg_emin) / (cfg%kg_ne - 1)
    center = [(cfg%kg_emin + (i - 1) * width, i = 1, cfg%kg_ne)]
    dos = 0.0_dp
    !$omp parallel do private(ix, iy, n, bin, w) reduction(+:dos) schedule(static)
    do ix = 1, cfg%kg_nkx
      do iy = 1, cfg%kg_nky
        w = levels(cfg, (ix - 0.5_dp) / cfg%kg_nkx * b1 + (iy - 0.5_dp) / cfg%kg_nky * b2)
        do n = 1, 2
          bin = floor((w(n) - cfg%kg_emin) / width + 0.5_dp) + 1
          if (bin >= 1 .and. bin <= cfg%kg_ne) dos(bin) = dos(bin) + 1.0_dp
        end do
      end do
    end do
    !$omp end parallel do
    dos = 2.0_dp * dos / (real(cfg%kg_nkx, dp) * cfg%kg_nky * width)
  end subroutine density_of_states

  function levels(cfg, kvec) result(e)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: kvec(2)
    real(dp) :: e(2)
    complex(dp) :: H(2, 2), dHx(2, 2), dHy(2, 2), U(2, 2)
    call graphene_hk_and_vel(kvec, cfg, H, dHx, dHy)
    call herm2_eigh(H, e, U)
  end function levels

  subroutine run_bands(cfg)
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: path(5, NPATH), center(cfg%kg_ne), dos(cfg%kg_ne)
    integer :: i, iunit

    call density_of_states(cfg, center, dos)
    call band_path(cfg, path)
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_bands.dat', status='replace', action='write')
    write(iunit, '(A)') '# path(|b1|)  k1  k2  E_lower(eV)  E_upper(eV)'
    write(iunit, '(5ES20.11)') path
    close(iunit)
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_dos.dat', status='replace', action='write')
    write(iunit, '(A)') '# bin_center(eV)  DOS(states/eV/cell)'
    write(iunit, '(2ES20.11)') (center(i), dos(i), i = 1, cfg%kg_ne)
    close(iunit)
    print '(A,A)', 'Written: ', trim(cfg%out_prefix)//'_bands.dat and _dos.dat'
    print '(A,F10.6)', '  states per cell inside the energy range (4 in total): ', sum(dos) * (center(2) - center(1))
  end subroutine run_bands

end module tb_bands
