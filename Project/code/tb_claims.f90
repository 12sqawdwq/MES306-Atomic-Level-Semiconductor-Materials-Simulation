module tb_claims
  ! Recomputes the numbers quoted in the report from the study tables in
  ! out_prefix and compares each with its printed value. A difference larger than
  ! the rounding of the printed value stops the run with an error.
  use tb_params, only: dp, G0_SI, KB_EV, sim_config_t
  implicit none
  private
  public :: check_claims

  character(len=512) :: folder
  integer :: checked, failed

contains

  subroutine check_claims(cfg)
    type(sim_config_t), intent(in) :: cfg
    folder = cfg%out_prefix
    checked = 0
    failed = 0
    print '(A,T66,2A14)', 'Quantity', 'calculated', 'report'
    call conductivity()
    call off_state()
    call contacts()
    call tunnelling()
    call currents()
    call further_results()
    call working_record()
    print '(I0,A,I0,A)', checked, ' numbers checked, ', failed, ' differ from the report'
    if (failed > 0) error stop 'Some report numbers were not reproduced'
  end subroutine check_claims

  subroutine claim(text, value, reported, rounding)
    character(len=*), intent(in) :: text
    real(dp), intent(in) :: value, reported, rounding
    logical :: ok
    ok = abs(value - reported) <= 0.501_dp * rounding
    checked = checked + 1
    if (.not. ok) failed = failed + 1
    print '(A,T66,2ES14.4E3,2X,A)', text, value, reported, merge('    ', 'FAIL', ok)
  end subroutine claim

  subroutine claim_below(text, value, limit)
    character(len=*), intent(in) :: text
    real(dp), intent(in) :: value, limit
    checked = checked + 1
    if (.not. value <= limit) failed = failed + 1
    print '(A,T66,ES14.4E3,A,ES13.4E3,2X,A)', text, value, '<', limit, merge('    ', 'FAIL', value <= limit)
  end subroutine claim_below

  subroutine load(name, ncol, t)
    character(len=*), intent(in) :: name
    integer, intent(in) :: ncol
    real(dp), allocatable, intent(out) :: t(:, :)
    real(dp) :: row(ncol)
    integer :: iunit, ios, n, i
    open(newunit=iunit, file=trim(folder)//name//'.dat', status='old', action='read', iostat=ios)
    if (ios /= 0) then
      print '(2A)', 'Missing table: ', trim(folder)//name//'.dat'
      error stop 'Run the study first'
    end if
    read(iunit, *)
    n = 0
    do
      read(iunit, *, iostat=ios) row
      if (ios /= 0) exit
      n = n + 1
    end do
    rewind(iunit)
    read(iunit, *)
    allocate(t(ncol, n))
    do i = 1, n
      read(iunit, *) t(:, i)
    end do
    close(iunit)
  end subroutine load

  function pick(t, columns, values, wanted) result(x)
    ! Entry of column wanted in the one row whose given columns hold the given values.
    real(dp), intent(in) :: t(:, :), values(:)
    integer, intent(in) :: columns(:), wanted
    real(dp) :: x
    integer :: i, found
    found = 0
    x = 0.0_dp
    do i = 1, size(t, 2)
      if (all(abs(t(columns, i) - values) <= 1.0e-7_dp * abs(values))) then
        found = found + 1
        x = t(wanted, i)
      end if
    end do
    if (found /= 1) error stop 'A table does not hold exactly one matching row'
  end function pick

  subroutine conductivity()
    ! Sections 3.1, 3.2, 3.4 and 4.1 to 4.3, Tables 2 and 4.
    real(dp), allocatable :: s(:, :), p(:, :), g(:, :), l(:, :), m(:, :), k(:, :)
    call load('gap_sweep', 6, s)
    call claim('KG conductivity, 1 eV, pristine (e2/h)', s(2, 1), 20.1_dp, 0.1_dp)
    call claim('KG conductivity, 1 eV, gapped', s(2, 6), 15.1_dp, 0.1_dp)
    call claim('  gapped / pristine', s(2, 6) / s(2, 1), 0.75_dp, 0.01_dp)
    call claim('NEGF conductivity, 1 eV, pristine', s(3, 1), 3.83_dp, 0.01_dp)
    call claim('NEGF conductivity, 1 eV, gapped', s(3, 6), 3.30_dp, 0.01_dp)
    call claim('  gapped / pristine', s(3, 6) / s(3, 1), 0.86_dp, 0.01_dp)
    call claim('ramp current at gap 0.4 eV / pristine', s(5, 4) / s(5, 1), 0.62_dp, 0.01_dp)
    call claim('fixed-profile current at gap 0.4 eV / pristine', s(6, 4) / s(6, 1), 0.82_dp, 0.01_dp)
    call load('trans_pristine', 5, p)
    call load('trans_gapped', 5, g)
    call claim('zero-bias transmission, 1 eV, pristine', pick(p, [1], [1.0_dp], 4), 0.277_dp, 0.001_dp)
    call claim('zero-bias transmission, 1 eV, gapped', pick(g, [1], [1.0_dp], 4), 0.238_dp, 0.001_dp)
    call claim('largest |T - mode count| of the matrix solver', &
               max(maxval(abs(p(4, :) - p(5, :))), maxval(abs(g(4, :) - g(5, :)))), 3.2e-4_dp, 0.1e-4_dp)
    call claim('loss at 25 meV, pristine, 0.5 eV (%)', &
               100.0_dp * (1.0_dp - pick(p, [1], [0.5_dp], 2) / pick(p, [1], [0.5_dp], 4)), 19.0_dp, 1.0_dp)
    call claim('loss at 25 meV, pristine, 2.7 eV (%)', &
               100.0_dp * (1.0_dp - pick(p, [1], [2.7_dp], 2) / pick(p, [1], [2.7_dp], 4)), 28.0_dp, 1.0_dp)
    call load('length', 9, l)
    call claim('GL/W, pristine, 1 eV, 2 cells', pick(l, [1, 2, 3, 5], [0.0_dp, 1.0e-6_dp, 2.0_dp, 1.0_dp], 8), &
               1.92_dp, 0.01_dp)
    call claim('GL/W, pristine, 1 eV, 16 cells', pick(l, [1, 2, 3, 5], [0.0_dp, 1.0e-6_dp, 16.0_dp, 1.0_dp], 8), &
               15.3_dp, 0.1_dp)
    call load('kg_pristine_100meV', 3, k)
    call claim('largest pristine KG conductivity, eta 100 meV', maxval(k(2, :)), 34.0_dp, 1.0_dp)
    call load('kg_pristine_12.5meV', 3, k)
    call claim('largest pristine KG conductivity, eta 12.5 meV', maxval(k(2, :)), 274.0_dp, 1.0_dp)
    call load('kg_gapped_50meV', 3, k)
    call claim('KG tail of the gapped sheet at 0.475 eV', pick(k, [1], [0.475_dp], 2), 0.33_dp, 0.01_dp)
    call load('method_scales', 4, m)
    call claim('mean free path at eta 50 meV (nm)', m(2, 1), 5.8_dp, 0.1_dp)
    call claim('length of equal conductivities (nm)', m(3, 1), 9.0_dp, 0.1_dp)
    call load('material_scales', 5, m)
    call claim('Table 4: L100 for 14 meV (nm)', m(2, 1), 270.0_dp, 10.0_dp)
    call claim('Table 4: L100 for 53 meV (nm)', m(2, 5), 71.0_dp, 1.0_dp)
    call claim('Table 4: L100 for 1 eV (nm)', m(2, 6), 3.7_dp, 0.1_dp)
    call claim('Table 4: field scale for 17 meV (V/um)', m(3, 2), 0.39_dp, 0.01_dp)
    call claim('Table 4: temperature scale for 40 meV (K)', m(4, 4), 50.0_dp, 1.0_dp)
    call claim('thermal factor at 300 K, 14 meV', m(5, 1), 0.76_dp, 0.01_dp)
    call claim('thermal factor at 300 K, 40 meV', m(5, 4), 0.46_dp, 0.01_dp)
  end subroutine conductivity

  subroutine off_state()
    ! Section 4.3.
    real(dp), allocatable :: k(:, :), g(:, :), w(:, :), m(:, :)
    call load('kg_neutrality', 4, k)
    call claim('neutral KG, pristine, eta 100 meV', pick(k, [1, 2], [0.0_dp, 0.1_dp], 3), 1.275_dp, 0.001_dp)
    call claim('neutral KG, pristine, eta 12.5 meV', pick(k, [1, 2], [0.0_dp, 0.0125_dp], 3), 1.273_dp, 0.001_dp)
    call claim('neutral KG, gapped, eta 100 meV', pick(k, [1, 2], [1.0_dp, 0.1_dp], 3), 0.0499_dp, 1.0e-4_dp)
    call claim('neutral KG, gapped, eta 12.5 meV', pick(k, [1, 2], [1.0_dp, 0.0125_dp], 3), 8.1e-4_dp, 1.0e-5_dp)
    call claim('pristine / gapped, eta 50 meV', k(3, 3) / k(3, 4), 99.0_dp, 1.0_dp)
    call claim('pristine / gapped, eta 12.5 meV', k(3, 7) / k(3, 8), 1572.0_dp, 1.0_dp)
    call claim('largest KG deviation from the Dirac value (%)', 100.0_dp * maxval(abs(k(3, :) / k(4, &
               :) - 1.0_dp)), 1.9_dp, 0.1_dp)
    call load('trans_gapped', 5, g)
    call claim('gapped T(0), eta 25 meV', pick(g, [1], [0.0_dp], 2), 1.1e-5_dp, 1.0e-6_dp)
    call claim('gapped T(0), eta 1 meV', pick(g, [1], [0.0_dp], 3), 1.8e-8_dp, 1.0e-9_dp)
    call claim('gapped T(0), eta 1 ueV', pick(g, [1], [0.0_dp], 4), 1.8e-14_dp, 1.0e-15_dp)
    call load('conductance_300K', 4, w)
    call claim('pristine NEGF conductivity at 300 K', w(3, 1), 0.135_dp, 0.001_dp)
    call load('method_scales', 4, m)
    call claim('broadening equal to the thermal KG term (meV)', 1.0e3_dp * m(4, 1), 0.4_dp, 0.1_dp)
  end subroutine off_state

  subroutine contacts()
    ! Section 4.4.
    real(dp), allocatable :: c(:, :)
    call load('contacts', 9, c)
    call claim('doped leads, 128 cells, shift -0.5 eV', pick(c, [1, 2, 3], [0.0_dp, -0.5_dp, 128.0_dp], 6), &
               1.269_dp, 0.001_dp)
    call claim('doped leads, 128 cells, shift -1.0 eV', pick(c, [1, 2, 3], [0.0_dp, -1.0_dp, 128.0_dp], 6), &
               1.258_dp, 0.001_dp)
    call claim('doped leads, 128 cells, shift -1.5 eV', pick(c, [1, 2, 3], [0.0_dp, -1.5_dp, 128.0_dp], 6), &
               1.239_dp, 0.001_dp)
    call claim('Fano factor, 128 cells, shift -0.5 eV', pick(c, [1, 2, 3], [0.0_dp, -0.5_dp, 128.0_dp], 7), &
               0.334_dp, 0.001_dp)
    call claim('Fano factor, 128 cells, shift -1.5 eV', pick(c, [1, 2, 3], [0.0_dp, -1.5_dp, 128.0_dp], 7), &
               0.337_dp, 0.001_dp)
    call claim('gap 1 eV, 4 cells, lattice', pick(c, [1, 3], [1.0_dp, 4.0_dp], 6), 0.196_dp, 0.001_dp)
    call claim('gap 1 eV, 4 cells, Eq. 9', pick(c, [1, 3], [1.0_dp, 4.0_dp], 9), 0.193_dp, 0.001_dp)
    call claim('gap 1 eV, 4 cells, below Eq. 8 (%)', &
               100.0_dp * (1.0_dp - pick(c, [1, 3], [1.0_dp, 4.0_dp], 6) / pick(c, [1, 3], [1.0_dp, 4.0_dp], 8)), &
               34.0_dp, 1.0_dp)
    call claim('gap 1 eV, 128 cells, above Eq. 8 (%)', &
               100.0_dp * (pick(c, [1, 3], [1.0_dp, 128.0_dp], 6) / pick(c, [1, 3], [1.0_dp, 128.0_dp], &
               8) - 1.0_dp), 28.0_dp, 1.0_dp)
    call claim_below('gaps up to 0.4 eV, 16 cells or more, deviation from Eq. 8', maxval(abs(c(6, :) / c(8, &
               :) - 1.0_dp), &
               c(1, :) > 0.0_dp .and. c(1, :) < 0.5_dp .and. c(3, :) > 15.0_dp), 0.05_dp)
  end subroutine contacts

  subroutine tunnelling()
    ! Sections 3.2, 4.5 and 4.6, Appendix B.
    real(dp), allocatable :: s(:, :), z(:, :), o(:, :), h(:, :), d(:, :), ratio(:), polarity(:)
    real(dp) :: first(5, 2), r, r_old
    integer :: i, j, k
    call load('spectra_pristine', 6, s)
    call claim('pristine T(0) at 0.5 V', pick(s, [1], [0.0_dp], 3), 0.044_dp, 0.001_dp)
    call claim('pristine T(0) at 1.5 V', pick(s, [1], [0.0_dp], 5), 0.106_dp, 0.001_dp)
    call claim('pristine T(0) at 2 V', pick(s, [1], [0.0_dp], 6), 0.124_dp, 0.001_dp)
    call load('spectra_gapped', 6, s)
    call claim('gapped T(0) at 1.5 V', pick(s, [1], [0.0_dp], 5), 0.0239_dp, 1.0e-4_dp)
    call load('zener', 8, z)
    allocate(ratio(size(z, 2)), polarity(size(z, 2)))
    ratio = z(6, :) / z(8, :)
    polarity = z(6, :) / z(7, :)
    call claim_below('pristine, 32 cells, deviation from Landau-Zener', &
               maxval(abs(ratio - 1.0_dp), z(1, :) < 0.1_dp .and. z(2, :) < 0.5_dp .and. z(3, :) > 31.0_dp), 0.008_dp)
    call claim_below('gap 0.4 eV, 32 cells, deviation, both polarities', max( &
               maxval(abs(ratio - 1.0_dp), abs(z(1, :) - 0.4_dp) < 0.1_dp .and. z(2, :) < 0.5_dp .and. z(3, &
               :) > 31.0_dp), &
               maxval(abs(z(7, :) / z(8, :) - 1.0_dp), &
                      abs(z(1, :) - 0.4_dp) < 0.1_dp .and. z(2, :) < 0.5_dp .and. z(3, :) > 31.0_dp)), 0.08_dp)
    call claim('gap 1 eV, smallest T / Landau-Zener', min(minval(ratio, z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp), &
               minval(z(7, :) / z(8, :), z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp)), 0.68_dp, 0.01_dp)
    call claim('gap 1 eV, largest T / Landau-Zener', max(maxval(ratio, z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp), &
               maxval(z(7, :) / z(8, :), z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp)), 2.1_dp, 0.1_dp)
    call claim('T(+V)/T(-V), linear ramp, smallest', minval(polarity, z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp), &
               0.80_dp, 0.01_dp)
    call claim('T(+V)/T(-V), linear ramp, largest', maxval(polarity, z(1, :) > 0.9_dp .and. z(2, :) < 0.5_dp), &
               0.89_dp, 0.01_dp)
    call claim('T(+V)/T(-V), per-cell ramp, smallest', minval(polarity, z(1, :) > 0.9_dp .and. z(2, :) > 0.5_dp), &
               1.44_dp, 0.01_dp)
    call claim('T(+V)/T(-V), per-cell ramp, largest', maxval(polarity, z(1, :) > 0.9_dp .and. z(2, :) > 0.5_dp), &
               1.90_dp, 0.01_dp)
    call load('onset_determinants', 3, d)
    call claim('threshold determinant D+, 4 cells', d(2, 1), -1.429_dp, 0.001_dp)
    call claim('threshold determinant D-, 4 cells', d(3, 1), 1.359_dp, 0.001_dp)
    call load('onset', 8, o)
    call claim_below('deviation from the 5/2 law at 10 ueV', maxval(abs(o(4, :) / o(8, :) - 1.0_dp), o(2, &
               :) < 1.1e-5_dp), 1.0e-4_dp)
    ! Excess bias of the first 5% deviation, interpolated on a logarithmic scale.
    first = 0.0_dp
    do i = 1, 5
      do j = 1, 2
        k = 58 * (i - 1) + 29 * (j - 1) + 1
        r_old = 0.0_dp
        do
          r = abs(o(4, k) / o(8, k) - 1.0_dp)
          if (r > 0.05_dp) exit
          r_old = r
          k = k + 1
        end do
        first(i, j) = 1.0e3_dp * exp(log(o(2, k-1)) + (0.05_dp - r_old) / (r - r_old) * log(o(2, k) / o(2, k-1)))
      end do
    end do
    call claim('first 5% deviation, 4 to 32 cells, smallest (meV)', minval(first(1:4, :)), 31.0_dp, 1.0_dp)
    call claim('first 5% deviation, 4 to 32 cells, largest (meV)', maxval(first(1:4, :)), 44.0_dp, 1.0_dp)
    call claim('first 5% deviation, 64 cells (meV)', minval(first(5, :)), 6.4_dp, 0.1_dp)
    call claim('intraband / interband, 32 cells, 12.5 meV', &
               pick(o, [1, 3], [32.0_dp, 1.0125_dp], 5) / pick(o, [1, 3], [32.0_dp, 1.0125_dp], 4), 7.8_dp, 0.1_dp)
    call load('onset_held', 7, h)
    call claim('current / law, 64 cells, 6.5 meV', pick(h, [1, 2], [64.0_dp, 1.0065_dp], 6), 1.050_dp, 0.001_dp)
    call claim('  with the channel held at threshold', pick(h, [1, 2], [64.0_dp, 1.0065_dp], 7), 0.839_dp, 0.001_dp)
    call claim('current / law, 32 cells, 6.5 meV', pick(h, [1, 2], [32.0_dp, 1.0065_dp], 6), 1.005_dp, 0.001_dp)
    call claim('  with the channel held at threshold', pick(h, [1, 2], [32.0_dp, 1.0065_dp], 7), 0.902_dp, 0.001_dp)
  end subroutine tunnelling

  subroutine currents()
    ! Sections 3.3 and 4.3, Table 1.
    real(dp), allocatable :: p(:, :), g(:, :), b(:, :), s(:, :), sweep(:, :)
    call load('iv_pristine', 6, p)
    call load('iv_gapped', 6, g)
    call load('iv_gapped_25meV', 3, b)
    call load('iv_subgap', 3, s)
    call load('gap_sweep', 6, sweep)
    call claim('ramp current at 1.5 V, pristine (uA)', pick(p, [1], [1.5_dp], 4), 7.75_dp, 0.01_dp)
    call claim('ramp current at 1.5 V, gapped', pick(g, [1], [1.5_dp], 4), 0.603_dp, 0.001_dp)
    call claim('  gapped / pristine (%)', 100.0_dp * pick(g, [1], [1.5_dp], 4) / pick(p, [1], [1.5_dp], 4), &
               7.8_dp, 0.1_dp)
    call claim('  midgap transmission, gapped / pristine (%)', 100.0_dp * sweep(4, 6) / sweep(4, 1), 23.0_dp, 1.0_dp)
    call claim('fixed-profile current at 1.5 V, pristine', pick(p, [1], [1.5_dp], 5), 12.0_dp, 0.1_dp)
    call claim('fixed-profile current at 1.5 V, gapped', pick(g, [1], [1.5_dp], 5), 3.84_dp, 0.01_dp)
    call claim('ramp current at 0.5 V, gapped', pick(g, [1], [0.5_dp], 4), 4.29e-10_dp, 1.0e-12_dp)
    call claim('ramp current at 1.05 V, gapped', pick(g, [1], [1.05_dp], 4), 3.2e-3_dp, 1.0e-4_dp)
    call claim('ramp current at +2 V, gapped', pick(g, [1], [2.0_dp], 4), 2.31_dp, 0.01_dp)
    call claim('ramp current at -2 V, gapped', pick(g, [1], [-2.0_dp], 4), -2.75_dp, 0.01_dp)
    call claim('pristine ramp below fixed profile, 0.5 V (%)', &
               100.0_dp * (1.0_dp - pick(p, [1], [0.5_dp], 4) / pick(p, [1], [0.5_dp], 5)), 28.0_dp, 1.0_dp)
    call claim('pristine ramp below fixed profile, 1.5 V (%)', &
               100.0_dp * (1.0_dp - pick(p, [1], [1.5_dp], 4) / pick(p, [1], [1.5_dp], 5)), 35.0_dp, 1.0_dp)
    call claim('gapped fixed / ramp at 0.5 V', pick(g, [1], [0.5_dp], 5) / pick(g, [1], [0.5_dp], 4), 2.3e4_dp, &
               1.0e3_dp)
    call claim('pristine / gapped ramp current at 1 V', pick(p, [1], [1.0_dp], 4) / pick(g, [1], [1.0_dp], 4), &
               9.0e9_dp, 1.0e9_dp)
    call claim('effect of 25 meV on the ramp current, 0.5 V', pick(b, [1], [0.5_dp], 2) / pick(g, [1], [0.5_dp], &
               4), 4.3e6_dp, 1.0e5_dp)
    call claim('effect of 25 meV on the fixed-profile current', pick(b, [1], [0.5_dp], 3) / pick(g, [1], &
               [0.5_dp], 5), 63.0_dp, 1.0_dp)
    call claim('error of the 25 meV ramp current, 1.5 V (%)', &
               100.0_dp * (pick(b, [1], [1.5_dp], 2) / pick(g, [1], [1.5_dp], 4) - 1.0_dp), 16.0_dp, 1.0_dp)
    call claim('error of the 25 meV ramp current, 2 V (%)', &
               100.0_dp * (pick(b, [1], [2.0_dp], 2) / pick(g, [1], [2.0_dp], 4) - 1.0_dp), -2.0_dp, 1.0_dp)
    call claim('0.75 V, eta 100 ueV', pick(s, [1], [1.0e-4_dp], 3), 9.3e-5_dp, 1.0e-6_dp)
    call claim('0.75 V, eta 0.1 ueV', pick(s, [1], [1.0e-7_dp], 3), 9.4e-8_dp, 1.0e-9_dp)
  end subroutine currents

  subroutine further_results()
    ! Appendix C.
    real(dp), allocatable :: b(:, :), m(:, :), t(:, :), c(:, :), s(:, :)
    call load('bands', 6, b)
    call claim('upper band at M, gap 1 eV (eV)', b(6, 121), 2.746_dp, 0.001_dp)
    call claim('upper band at Gamma, gap 1 eV (eV)', b(6, 1), 8.115_dp, 0.001_dp)
    call load('resolved', 4, m)
    call load('gap_sweep', 6, s)
    call claim('mode transmission at K, pristine', pick(m, [1], [1.0_dp / 3.0_dp], 2), 0.998_dp, 0.001_dp)
    call claim('mode transmission at K, 0.4 eV', pick(m, [1], [1.0_dp / 3.0_dp], 3), 0.804_dp, 0.001_dp)
    call claim('mode transmission at K, 1 eV', pick(m, [1], [1.0_dp / 3.0_dp], 4), 0.269_dp, 0.001_dp)
    call claim_below('mean of all modes against the other solver', maxval(abs(sum(m(2:4, :), &
               2) / 1200.0_dp - s(4, [1, 4, 6]))), &
               1.0e-6_dp)
    call load('thermal', 7, t)
    call claim('interband change, 100 to 300 K, 0.5 V (nA)', 1.0e3_dp * (pick(t, [1, 2, 3], [0.0_dp, 300.0_dp, &
               0.5_dp], 4) &
               - pick(t, [1, 2, 3], [0.0_dp, 100.0_dp, 0.5_dp], 4)), -17.1_dp, 0.1_dp)
    call claim('intraband change, 100 to 300 K, 0.5 V (nA)', 1.0e3_dp * (pick(t, [1, 2, 3], [0.0_dp, 300.0_dp, &
               0.5_dp], 5) &
               - pick(t, [1, 2, 3], [0.0_dp, 100.0_dp, 0.5_dp], 5)), 18.1_dp, 0.1_dp)
    call claim('intraband current, gap 0.1 eV, 100 K (nA)', &
               1.0e3_dp * pick(t, [1, 2, 3], [0.1_dp, 100.0_dp, 0.5_dp], 5), 0.019_dp, 0.001_dp)
    call claim('intraband current, gap 0.1 eV, 300 K (nA)', &
               1.0e3_dp * pick(t, [1, 2, 3], [0.1_dp, 300.0_dp, 0.5_dp], 5), 6.2_dp, 0.1_dp)
    call load('contacts', 9, c)
    call claim('gap 0.4 eV, 16 cells, GL/W', pick(c, [1, 3], [0.4_dp, 16.0_dp], 6), 0.061_dp, 0.001_dp)
    call claim('gap 0.4 eV, 16 cells, Fano factor', pick(c, [1, 3], [0.4_dp, 16.0_dp], 7), 0.977_dp, 0.001_dp)
  end subroutine further_results

  subroutine working_record()
    ! Appendix D.
    real(dp), allocatable :: g(:, :), w(:, :), m(:, :), e(:, :), k(:, :), s(:, :), b(:, :)
    real(dp) :: kt, x, narrow, wide, f
    integer :: i
    call load('kg_coarse_mesh', 4, k)
    call claim('KG on a 60 x 60 mesh, eta 1 meV', k(3, 1), 28059.0_dp, 1.0_dp)
    call load('grid_control', 5, g)
    call claim('per-cell ramp, eta 25 meV, 0.75 V (uA)', pick(g, [1, 2, 3], [800.0_dp, 321.0_dp, 0.75_dp], 4), &
               0.026_dp, 0.001_dp)
    call claim_below('  largest change on either finer grid (uA)', &
               max(maxval(abs(g(4:5, 7:12) - g(4:5, 1:6))), maxval(abs(g(4:5, 13:18) - g(4:5, 1:6)))), 1.5e-7_dp)
    call load('broadening_1500mV', 10, b)
    call claim('per-cell ramp, eta 1 ueV, 1.5 V (uA)', pick(b, [1, 2], [1.0_dp, 1.0e-6_dp], 9), 0.7402_dp, 1.0e-4_dp)
    call load('iv_subgap', 3, s)
    call claim('0.75 V, 1 neV: excess over a linear law (uA)', &
               pick(s, [1], [1.0e-9_dp], 3) - 1.0e-5_dp * pick(s, [1], [1.0e-4_dp], 3), 4.2e-10_dp, 1.0e-11_dp)
    call load('window', 6, w)
    kt = KB_EV * 300.0_dp
    narrow = 0.0_dp
    do i = 1, size(w, 2)
      if (abs(w(2, i)) > 0.3201_dp) cycle
      f = 1.0_dp
      if (abs(w(2, i)) > 0.3199_dp) f = 0.5_dp
      x = w(2, i) / kt
      narrow = narrow + f * w(3, i) * sinh(0.05_dp / kt) / (cosh(x) + cosh(0.05_dp / kt)) * 1.0e-3_dp
    end do
    narrow = 1.0e6_dp * G0_SI * narrow
    wide = w(5, 1)
    call claim('0.1 V, energy grid of 0.32 eV (uA)', narrow, 1.51e-13_dp, 1.0e-15_dp)
    call claim('0.1 V, energy grid of 1 eV (uA)', wide, 4.89e-10_dp, 1.0e-12_dp)
    call load('iv_matrix', 6, m)
    call claim('Table 8: matrix solver, pristine (uA)', pick(m, [1, 2, 3, 4], [0.0_dp, 2000.0_dp, 401.0_dp, &
               1.5_dp], 5), &
               7.752060_dp, 1.0e-6_dp)
    call claim('Table 8: matrix solver, gapped (uA)', pick(m, [1, 2, 3, 4], [1.0_dp, 2000.0_dp, 401.0_dp, &
               1.5_dp], 5), &
               0.603210_dp, 1.0e-6_dp)
    call load('iv_gapped', 6, e)
    call claim('Table 8: solver without broadening, gapped (uA)', pick(e, [1], [1.5_dp], 4), 0.603463_dp, 1.0e-6_dp)
    call claim_below('Appendix B: matrix against that solver, 1.5 and 2 V', max( &
               abs(pick(m, [1, 2, 3, 4], [1.0_dp, 2000.0_dp, 401.0_dp, 1.5_dp], 5) / pick(e, [1], [1.5_dp], &
               4) - 1.0_dp), &
               abs(pick(m, [1, 2, 3, 4], [1.0_dp, 2000.0_dp, 401.0_dp, 2.0_dp], 5) / pick(e, [1], [2.0_dp], &
               4) - 1.0_dp)), 5.0e-4_dp)
  end subroutine working_record

end module tb_claims
