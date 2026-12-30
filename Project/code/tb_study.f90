module tb_study
  ! Runs every calculation behind the report and writes its tables. All settings
  ! are fixed here; out_prefix is the only input that is used.
  use iso_fortran_env, only: output_unit
  use tb_params, only: dp, PI, G0_SI, KB_EV, sim_config_t
  use tb_model,  only: verify_model
  use tb_bands,  only: band_path, density_of_states, NPATH
  use tb_kubo,   only: kubo_spectrum
  use tb_negf,   only: verify_recursion, compute_negf_transmission, channel_transmission, landauer_current
  use tb_exact,  only: exact_currents, exact_spectrum, threshold_determinant
  implicit none
  private
  public :: run_study

  real(dp), parameter :: A = 2.46_dp, T_HOP = 2.7_dp       ! lattice constant (angstrom), hopping (eV)
  real(dp), parameter :: HV = 0.5_dp * sqrt(3.0_dp) * A * T_HOP  ! hbar*v (eV angstrom)
  real(dp), parameter :: CELL = sqrt(3.0_dp) * A           ! length of one four-atom cell (angstrom)
  real(dp), parameter :: SHEET = 2.0_dp * sqrt(3.0_dp)     ! GL/W in e^2/h = SHEET * cells * T
  real(dp), parameter :: COHERENT = 1.0e-6_dp              ! negligible broadening (eV)
  real(dp), parameter :: GAPS(2) = [0.0_dp, 1.0_dp]
  character(len=8), parameter :: CASES(2) = ['pristine', 'gapped  ']
  character(len=*), parameter :: IV = 'V I_interband(uA) I_intraband(uA) I_ramp(uA) I_fixed(uA) onset_law(uA)'
  character(len=512) :: folder

contains

  subroutine run_study(cfg)
    type(sim_config_t), intent(in) :: cfg
    type(sim_config_t) :: c
    integer :: i

    folder = cfg%out_prefix
    do i = 1, 2
      c%gap_delta = GAPS(i)
      call verify_model(c)
      c%negf_eta = 1.0e-3_dp
      call verify_recursion(c)
    end do
    call bands_and_dos()
    call kubo_broadening()
    call equilibrium_spectra()
    call gap_sweep()
    call mode_resolved()
    call temperature()
    call doped_contacts()
    call landau_zener()
    call biased_spectra_and_currents()
    call threshold()
    call matrix_currents()
    call broadening_at_bias()
    call length_scaling()
    call scales()
    print '(A,A)', 'Study complete: ', trim(folder)
  end subroutine run_study

  subroutine save_table(name, header, rows)
    character(len=*), intent(in) :: name, header
    real(dp), intent(in) :: rows(:, :)
    character(len=32) :: form
    integer :: iunit

    write(form, '(A,I0,A)') '(', size(rows, 1), 'ES16.7E3)'
    open(newunit=iunit, file=trim(folder)//name//'.dat', status='replace', action='write')
    write(iunit, '(A)') '# '//header
    write(iunit, form) rows
    close(iunit)
    print '(A,A)', 'wrote ', name//'.dat'
    flush(output_unit)
  end subroutine save_table

  elemental function grid(first, step, i) result(x)
    ! Grid value free of accumulated round-off, so that 0 and 1 are exact.
    real(dp), intent(in) :: first, step
    integer, intent(in) :: i
    real(dp) :: x
    x = anint((first + step * (i - 1)) * 1.0e8_dp) / 1.0e8_dp
  end function grid

  elemental function kg_dirac(energy, mass, eta) result(sigma)
    ! Eq. 3: KG conductivity (e^2/h) of a massive Dirac cone.
    real(dp), intent(in) :: energy, mass, eta
    real(dp) :: sigma, e, d
    e = abs(energy)
    if (e < 1.0e-9_dp) then
      sigma = 4.0_dp / PI * eta**2 / (eta**2 + mass**2)
    else
      d = 2.0_dp * e * eta
      sigma = 2.0_dp / PI * (1.0_dp + (e**2 + eta**2 - mass**2) / d &
              * (0.5_dp * PI + atan((e**2 - eta**2 - mass**2) / d)))
    end if
  end function kg_dirac

  elemental function modes(energy, mass) result(t)
    ! Eq. 6: open modes per transverse period of the uniform device.
    real(dp), intent(in) :: energy, mass
    real(dp) :: t, x
    x = sqrt(max(energy**2 - mass**2, 0.0_dp)) / T_HOP
    if (x < 1.0_dp) then
      t = 2.0_dp / PI * (acos(0.5_dp * (1.0_dp - x)) - acos(0.5_dp * (1.0_dp + x)))
    else
      t = 2.0_dp / PI * acos(min(1.0_dp, 0.5_dp * (x - 1.0_dp)))
    end if
  end function modes

  function ideal_contacts(u) result(sheet_g)
    ! Eq. 8: GL/W (e^2/h) at neutrality between highly doped leads, u = mL/hv.
    real(dp), intent(in) :: u
    real(dp) :: sheet_g, x
    integer, parameter :: N = 400000
    integer :: i
    sheet_g = 0.0_dp
    do i = 0, N
      x = 40.0_dp * i / N
      sheet_g = sheet_g + merge(0.5_dp, 1.0_dp, i == 0 .or. i == N) / cosh(sqrt(x**2 + u**2))**2
    end do
    sheet_g = 4.0_dp / PI * sheet_g * 40.0_dp / N
  end function ideal_contacts

  function finite_contacts(length, mass, doping) result(sheet_g)
    ! Eq. 9 integrated over the open lead modes.
    real(dp), intent(in) :: length, mass, doping
    real(dp) :: sheet_g, q, q_old, f, f_old, kappa
    integer, parameter :: N = 400000
    integer :: i
    sheet_g = 0.0_dp
    q_old = 0.0_dp
    f_old = 0.0_dp
    do i = 0, N - 1
      q = sin(0.5_dp * PI * i / N) * sqrt(doping**2 - mass**2)
      kappa = sqrt(mass**2 + q**2) / HV
      f = 1.0_dp / (1.0_dp + doping**2 / (doping**2 - mass**2 - q**2) * sinh(kappa * length)**2)
      if (i > 0) sheet_g = sheet_g + 0.5_dp * (f + f_old) * (q - q_old)
      q_old = q
      f_old = f
    end do
    sheet_g = 4.0_dp * length / (PI * HV) * sheet_g
  end function finite_contacts

  function device(gap, cells) result(c)
    ! Uniform coherent device with the atom-resolved ramp at 300 K.
    real(dp), intent(in) :: gap
    integer, intent(in) :: cells
    type(sim_config_t) :: c
    c%gap_delta = gap
    c%negf_nx_dev = cells
    c%negf_eta = COHERENT
    c%negf_nky = 8000
  end function device

  subroutine single_energy(c, energy, bias, t, fano)
    ! Matrix transmission and Fano factor at one energy.
    type(sim_config_t), intent(inout) :: c
    real(dp), intent(in) :: energy, bias
    real(dp), intent(out) :: t, fano
    real(dp) :: e(1), t1(1), t2(1)
    c%negf_ne = 1
    c%negf_emin = energy
    call compute_negf_transmission(c, bias, e, t1, t2)
    t = t1(1)
    fano = 1.0_dp - t2(1) / t1(1)
  end subroutine single_energy

  subroutine matrix_bias(gap, eta, ramp, nky, ne, reach, v, current, energy, biased, zero_bias)
    ! Matrix solver: ramp and fixed currents (uA) at each bias, and the spectra
    ! at the last bias.
    real(dp), intent(in) :: gap, eta, reach, v(:)
    character(len=*), intent(in) :: ramp
    integer, intent(in) :: nky, ne
    real(dp), intent(out) :: current(2, size(v)), energy(ne), biased(ne), zero_bias(ne)
    type(sim_config_t) :: c
    integer :: i
    c = device(gap, 4)
    c%negf_eta = eta
    c%negf_ramp = ramp
    c%negf_nky = nky
    c%negf_ne = ne
    c%negf_emin = -reach
    c%negf_emax = reach
    call compute_negf_transmission(c, 0.0_dp, energy, zero_bias)
    do i = 1, size(v)
      call compute_negf_transmission(c, v(i), energy, biased)
      current(:, i) = 1.0e6_dp * [landauer_current(c, energy, biased, v(i)), landauer_current(c, energy, zero_bias, v(i))]
    end do
  end subroutine matrix_bias

  subroutine bands_and_dos()
    ! Fig. 9.
    real(dp), parameter :: G(3) = [0.0_dp, 0.4_dp, 1.0_dp]
    type(sim_config_t) :: c
    real(dp) :: path(5, NPATH), bands(6, NPATH), center(328), dos(4, 328)
    integer :: i
    c%kg_nkx = 4800
    c%kg_nky = 4798       ! unequal divisions keep the states at |t| off the bin edges
    c%kg_ne = 328
    c%kg_emin = -8.175_dp
    c%kg_emax = 8.175_dp
    do i = 1, 3
      c%gap_delta = G(i)
      call band_path(c, path)
      bands(3 + i, :) = anint(path(5, :) * 1.0e8_dp) / 1.0e8_dp
      call density_of_states(c, center, dos(1 + i, :))
    end do
    bands(1:3, :) = path(1:3, :)
    dos(1, :) = grid(center, 0.0_dp, 1)
    call save_table('bands', 's/|b1| k1 k2 positive_energy(eV): gap0 gap0.4 gap1', bands)
    call save_table('dos', 'bin_center(eV) DOS(states/eV/primitive_cell): gap0 gap0.4 gap1', dos)
  end subroutine bands_and_dos

  subroutine kubo_broadening()
    ! Figs. 2a, 6a and 10, and one mesh that is too coarse.
    real(dp), parameter :: ETAS(4) = [0.1_dp, 0.05_dp, 0.025_dp, 0.0125_dp]
    character(len=4), parameter :: LABEL(4) = ['100 ', '50  ', '25  ', '12.5']
    type(sim_config_t) :: c
    real(dp) :: e(401), sxx(401), syy(401), rows(3, 401), neutral(4, 8)
    integer :: i, j
    do i = 1, 4
      do j = 1, 2
        c%gap_delta = GAPS(j)
        c%kg_eta = ETAS(i)
        c%kg_nkx = merge(750, 3000, i <= 2)
        c%kg_nky = c%kg_nkx
        call kubo_spectrum(c, e, sxx, syy)
        rows(1, :) = grid(e, 0.0_dp, 1)
        rows(2, :) = sxx
        rows(3, :) = kg_dirac(rows(1, :), 0.5_dp * GAPS(j), ETAS(i))
        call save_table('kg_'//trim(CASES(j))//'_'//trim(LABEL(i))//'meV', &
                        'E(eV) sigma_xx(e2/h) Dirac_closed_form', rows)
        neutral(:, 2 * (i - 1) + j) = [GAPS(j), ETAS(i), rows(2:3, 201)]
      end do
    end do
    call save_table('kg_neutrality', 'gap(eV) eta(eV) sigma_xx(0) Dirac_closed_form', neutral)
    c = sim_config_t(kg_nkx=60, kg_nky=60, kg_ne=1, kg_emin=0.0_dp, kg_eta=1.0e-3_dp)
    call kubo_spectrum(c, e(1:1), sxx(1:1), syy(1:1))
    call save_table('kg_coarse_mesh', 'mesh eta(eV) sigma_xx(0) Dirac_closed_form', &
                    reshape([60.0_dp, 1.0e-3_dp, sxx(1), kg_dirac(0.0_dp, 0.0_dp, 1.0e-3_dp)], [4, 1]))
  end subroutine kubo_broadening

  subroutine equilibrium_spectra()
    ! Figs. 2b and 6b.
    real(dp), parameter :: ETAS(3) = [0.025_dp, 1.0e-3_dp, COHERENT]
    type(sim_config_t) :: c
    real(dp) :: e(301), rows(5, 301)
    integer :: i, j
    do j = 1, 2
      c = device(GAPS(j), 4)
      c%negf_ne = 301
      c%negf_emin = -3.0_dp
      c%negf_emax = 3.0_dp
      do i = 1, 3
        c%negf_eta = ETAS(i)
        call compute_negf_transmission(c, 0.0_dp, e, rows(1 + i, :))
      end do
      rows(1, :) = grid(e, 0.0_dp, 1)
      rows(5, :) = modes(rows(1, :), 0.5_dp * GAPS(j))
      call save_table('trans_'//trim(CASES(j)), 'E(eV) T(25meV) T(1meV) T(1ueV) exact_modes', rows)
    end do
  end subroutine equilibrium_spectra

  subroutine gap_sweep()
    ! Table 2 and Fig. 5.
    real(dp), parameter :: G(6) = [0.0_dp, 0.1_dp, 0.2_dp, 0.4_dp, 0.7_dp, 1.0_dp]
    type(sim_config_t) :: c
    real(dp) :: rows(6, 6), e(1), sxx(1), syy(1), t, fano, current(5), midgap(1)
    integer :: i
    do i = 1, 6
      c = device(G(i), 4)
      c%kg_nkx = 750
      c%kg_nky = 750
      c%kg_ne = 1
      c%kg_emin = 1.0_dp
      c%kg_eta = 0.05_dp
      call kubo_spectrum(c, e, sxx, syy)
      call single_energy(c, 1.0_dp, 0.0_dp, t, fano)
      current = exact_currents(c, 1.5_dp)
      midgap = exact_spectrum(c, 1.5_dp, [0.0_dp])
      rows(:, i) = [G(i), sxx(1), SHEET * 4 * t, midgap(1), current(3), current(4)]
    end do
    call save_table('gap_sweep', 'gap(eV) KG(1eV) GL/W(1eV) T(0,1.5V) I_ramp(1.5V,uA) I_fixed(1.5V,uA)', rows)
  end subroutine gap_sweep

  subroutine mode_resolved()
    ! Fig. 12.
    real(dp), parameter :: G(3) = [0.0_dp, 0.4_dp, 1.0_dp]
    real(dp) :: rows(4, 1200)
    integer :: i, k
    do k = 1, 1200
      rows(1, k) = (k - 1) / 1200.0_dp
      do i = 1, 3
        rows(1 + i, k) = channel_transmission(device(G(i), 4), 0.0_dp, rows(1, k), 1.5_dp)
      end do
    end do
    call save_table('resolved', 'ky*a/(2*pi) T(E=0,V=1.5): gap0 gap0.4 gap1', rows)
  end subroutine mode_resolved

  subroutine temperature()
    ! Fig. 14, and the 300 K conductivity of the uniform device from the
    ! fixed-profile current at a bias far below kT/e.
    real(dp), parameter :: G(4) = [0.0_dp, 0.1_dp, 0.4_dp, 1.0_dp], V_SMALL = 1.0e-4_dp
    type(sim_config_t) :: c
    real(dp) :: rows(7, 72), warm(4, 2), current(5), e, kt, average
    integer :: i, j, k, n
    n = 0
    do i = 1, 4
      do j = 1, 6
        c = device(G(i), 4)
        c%temp_k = 50.0_dp * (j + 1)
        do k = 1, 3
          n = n + 1
          current = exact_currents(c, 0.5_dp * k)
          rows(:, n) = [G(i), c%temp_k, 0.5_dp * k, current(1:4)]
        end do
      end do
    end do
    call save_table('thermal', 'gap(eV) temperature(K) V inter intra ramp fixed (currents in uA)', rows)
    kt = KB_EV * 300.0_dp
    do i = 1, 2
      current = exact_currents(device(GAPS(i), 4), V_SMALL)
      average = 0.0_dp
      do j = 0, 60000
        e = -3.0_dp + j * 1.0e-4_dp
        average = average + modes(e, 0.5_dp * GAPS(i)) / (4.0_dp * kt * cosh(e / (2.0_dp * kt))**2) * 1.0e-4_dp
      end do
      warm(:, i) = [GAPS(i), 300.0_dp, SHEET * 4 * current(4) * 1.0e-6_dp / (G0_SI * V_SMALL), SHEET * 4 * average]
    end do
    call save_table('conductance_300K', 'gap(eV) temperature(K) GL/W(e2/h) mode_count_average', warm)
  end subroutine temperature

  subroutine doped_contacts()
    ! Figs. 7 and 13.
    real(dp), parameter :: G(7) = [0.0_dp, 0.0_dp, 0.0_dp, 0.1_dp, 0.2_dp, 0.4_dp, 1.0_dp]
    real(dp), parameter :: SHIFT(7) = [-0.5_dp, -1.0_dp, -1.5_dp, -1.0_dp, -1.0_dp, -1.0_dp, -1.0_dp]
    type(sim_config_t) :: c
    real(dp) :: rows(9, 42), t, fano, length, u
    integer :: i, j, n, cells
    n = 0
    do i = 1, 7
      do j = 2, 7
        n = n + 1
        cells = 2**j
        length = cells * CELL
        u = 0.5_dp * G(i) * length / HV
        c = device(G(i), cells)
        c%negf_lead_shift = SHIFT(i)
        call single_energy(c, 0.0_dp, 0.0_dp, t, fano)
        rows(:, n) = [G(i), SHIFT(i), real(cells, dp), length, u, SHEET * cells * t, fano, &
                      ideal_contacts(u), finite_contacts(length, 0.5_dp * G(i), -SHIFT(i))]
      end do
    end do
    call save_table('contacts', &
      'gap(eV) lead_shift(eV) cells L(A) u=mL/hv GL/W(e2/h) Fano Dirac_GL/W finite_contact_GL/W', rows)
  end subroutine doped_contacts

  subroutine landau_zener()
    ! Figs. 8a and 15a: midgap transmission against Eq. 10 for two profiles.
    real(dp), parameter :: G(3) = [0.0_dp, 0.4_dp, 1.0_dp]
    character(len=5), parameter :: RAMP(2) = ['atom ', 'layer']
    type(sim_config_t) :: c
    real(dp) :: rows(8, 120), v, field, plus, minus, fano, law
    integer :: i, j, k, l, n, cells
    n = 0
    do i = 1, 3
      do j = 1, 2
        do k = 2, 5
          cells = 2**k
          do l = 0, 4
            n = n + 1
            v = 1.2_dp + 0.2_dp * l
            field = v / (cells * CELL)
            c = device(G(i), cells)
            c%negf_ramp = RAMP(j)
            call single_energy(c, 0.0_dp, v, plus, fano)
            call single_energy(c, 0.0_dp, -v, minus, fano)
            law = A / PI * sqrt(field / HV) * exp(-PI * (0.5_dp * G(i))**2 / (HV * field))
            rows(:, n) = [G(i), real(j - 1, dp), real(cells, dp), v, field, plus, minus, law]
          end do
        end do
      end do
    end do
    call save_table('zener', 'gap(eV) layer_ramp cells V F(eV/A) T(0,+V) T(0,-V) Landau_Zener', rows)
  end subroutine landau_zener

  subroutine biased_spectra_and_currents()
    ! Figs. 3 and 4, Table 1 (no broadening).
    real(dp) :: spectra(6, 801), sweep(6, 161)
    integer :: i, j, k
    do i = 1, 2
      spectra(1, :) = grid(-2.0_dp, 0.005_dp, [(k, k = 1, 801)])
      do j = 0, 4
        spectra(2 + j, :) = exact_spectrum(device(GAPS(i), 4), 0.5_dp * j, spectra(1, :))
      end do
      call save_table('spectra_'//trim(CASES(i)), 'E(eV) T(0V) T(0.5V) T(1V) T(1.5V) T(2V)', spectra)
      do k = 1, 161
        sweep(1, k) = grid(-2.0_dp, 0.025_dp, k)
        sweep(2:6, k) = exact_currents(device(GAPS(i), 4), sweep(1, k))
      end do
      call save_table('iv_'//trim(CASES(i)), IV, sweep)
    end do
  end subroutine biased_spectra_and_currents

  subroutine threshold()
    ! Figs. 8b and 15b: interband current just above eV = gap, for both polarities.
    ! 'held' repeats it with the channel potential frozen at threshold.
    type(sim_config_t) :: c
    real(dp) :: rows(8, 290), held(7, 10), det(3, 5), delta, v, live(5), frozen(5), log_scale
    integer :: i, j, k, n, cells
    n = 0
    do i = 1, 5
      cells = 2**(i + 1)
      c = device(1.0_dp, cells)
      det(1, i) = cells
      do j = 0, 1
        call threshold_determinant(c, real(1 - 2 * j, dp), det(2 + j, i), log_scale)
        do k = 0, 28
          ! 28 logarithmic steps from 10 ueV to 0.32 eV; 12.5 meV is inserted in order.
          delta = 10.0_dp**(-5.0_dp + merge(k, k - 1, k < 19) / 6.0_dp)
          if (k == 19) delta = 0.0125_dp
          n = n + 1
          v = (1 - 2 * j) * (1.0_dp + delta)
          rows(:, n) = [real(cells, dp), delta, v, exact_currents(c, v)]
        end do
        v = (1 - 2 * j) * 1.0065_dp
        c%negf_ramp = 'atom'
        live = exact_currents(c, v)
        c%negf_ramp = 'held'
        frozen = exact_currents(c, v)
        c%negf_ramp = 'atom'
        held(:, 2 * i - 1 + j) = [real(cells, dp), v, live(1), frozen(1), live(5), live(1) / live(5), frozen(1) / frozen(5)]
      end do
    end do
    call save_table('onset', 'cells delta(eV) '//IV, rows)
    call save_table('onset_held', 'cells V I_interband(uA) I_held(uA) onset_law(uA) ratio held_ratio', held)
    call save_table('onset_determinants', 'cells D(+V) D(-V)', det)
  end subroutine threshold

  subroutine matrix_currents()
    ! Table 8, the 25 meV symbols of Fig. 4, and Figs. 16a and 17.
    integer, parameter :: NKY(3) = [2000, 4000, 2000], NE(3) = [401, 401, 801]
    real(dp), parameter :: ETAS(5) = [1.0e-4_dp, 1.0e-5_dp, 1.0e-6_dp, 1.0e-7_dp, 1.0e-9_dp]
    real(dp) :: rows(6, 30), v5(5), v9(9), i5(2, 5), i9(2, 9), i1(2, 1), subgap(3, 5), window(6, 2001)
    real(dp), allocatable :: e(:), t(:), t0(:)
    integer :: i, j, k, n
    v5 = [(0.5_dp * k, k = 0, 4)]
    v9 = [(0.25_dp * k, k = 0, 8)]
    n = 0
    do i = 1, 2
      do j = 1, 3
        allocate(e(NE(j)), t(NE(j)), t0(NE(j)))
        call matrix_bias(GAPS(i), COHERENT, 'atom', NKY(j), NE(j), 2.0_dp, v5, i5, e, t, t0)
        deallocate(e, t, t0)
        do k = 1, 5
          n = n + 1
          rows(:, n) = [GAPS(i), real(NKY(j), dp), real(NE(j), dp), v5(k), i5(:, k)]
        end do
      end do
    end do
    call save_table('iv_matrix', 'gap(eV) nky ne V I_ramp(uA) I_fixed(uA)', rows)
    allocate(e(321), t(321), t0(321))
    do i = 1, 2
      call matrix_bias(GAPS(i), 0.025_dp, 'atom', 800, 321, 2.0_dp, v9, i9, e, t, t0)
      call save_table('iv_'//trim(CASES(i))//'_25meV', 'V I_ramp(uA) I_fixed(uA)', &
                      reshape([(v9(k), i9(:, k), k = 1, 9)], [3, 9]))
    end do
    deallocate(e, t, t0)
    allocate(e(401), t(401), t0(401))
    do i = 1, 5
      call matrix_bias(1.0_dp, ETAS(i), 'atom', 2000, 401, 2.0_dp, [0.75_dp], i1, e, t, t0)
      subgap(:, i) = [ETAS(i), 0.75_dp, i1(1, 1)]
    end do
    deallocate(e, t, t0)
    call save_table('iv_subgap', 'eta(eV) V I_ramp(uA)', subgap)
    allocate(e(2001), t(2001), t0(2001))
    call matrix_bias(1.0_dp, COHERENT, 'atom', 800, 2001, 1.0_dp, [0.1_dp], i1, e, t, t0)
    do k = 1, 2001
      window(:, k) = [0.1_dp, grid(e(k), 0.0_dp, 1), t(k), t0(k), i1(:, 1)]
    end do
    call save_table('window', 'V E(eV) T(E,V) T(E,0) full_ramp(uA) full_fixed(uA)', window)
  end subroutine matrix_currents

  subroutine broadening_at_bias()
    ! Fig. 16b and Table 7 (per-cell ramp), and the grid test at 25 meV.
    real(dp), parameter :: ETAS(6) = [0.025_dp, 0.005_dp, 0.001_dp, COHERENT, 0.001_dp, 0.001_dp]
    integer, parameter :: NKY(6) = [2000, 2000, 2000, 2000, 4000, 2000], NE(6) = [401, 401, 401, 401, 401, 801]
    integer, parameter :: NKY_C(3) = [800, 1600, 800], NE_C(3) = [321, 321, 641]
    real(dp) :: rows(10, 12), i1(2, 1), v(6), i6(2, 6), control(5, 18)
    real(dp), allocatable :: e(:), t(:), t0(:)
    integer :: i, j, k, n, mid, high
    n = 0
    do i = 1, 2
      do j = 1, 6
        n = n + 1
        allocate(e(NE(j)), t(NE(j)), t0(NE(j)))
        call matrix_bias(GAPS(i), ETAS(j), 'layer', NKY(j), NE(j), 2.0_dp, [1.5_dp], i1, e, t, t0)
        mid = minloc(abs(e), 1)
        high = minloc(abs(e - 0.75_dp), 1)
        rows(:, n) = [GAPS(i), ETAS(j), real(NKY(j), dp), real(NE(j), dp), t(mid), t0(mid), t(high), t0(high), i1(:, 1)]
        deallocate(e, t, t0)
      end do
    end do
    call save_table('broadening_1500mV', &
      'gap eta nky ne ramp_T(0) fixed_T(0) ramp_T(0.75) fixed_T(0.75) I_ramp(uA) I_fixed(uA)', rows)
    v = [(0.25_dp * k, k = 1, 6)]
    do j = 1, 3
      allocate(e(NE_C(j)), t(NE_C(j)), t0(NE_C(j)))
      call matrix_bias(1.0_dp, 0.025_dp, 'layer', NKY_C(j), NE_C(j), 2.0_dp, v, i6, e, t, t0)
      deallocate(e, t, t0)
      do k = 1, 6
        control(:, 6 * (j - 1) + k) = [real(NKY_C(j), dp), real(NE_C(j), dp), v(k), i6(:, k)]
      end do
    end do
    call save_table('grid_control', 'nky ne V I_ramp(uA) I_fixed(uA) at gap 1 eV, eta 25 meV, per-cell ramp', control)
  end subroutine broadening_at_bias

  subroutine length_scaling()
    ! Fig. 11.
    real(dp), parameter :: ETAS(2) = [0.025_dp, COHERENT]
    type(sim_config_t) :: c
    real(dp) :: rows(9, 32), t, fano
    integer :: i, j, k, l, n, cells
    n = 0
    do i = 1, 2
      do j = 1, 2
        do k = 1, 4
          cells = 2**k
          do l = 0, 1
            n = n + 1
            c = device(GAPS(i), cells)
            c%negf_eta = ETAS(j)
            call single_energy(c, real(l, dp), 0.0_dp, t, fano)
            rows(:, n) = [GAPS(i), ETAS(j), real(cells, dp), cells * CELL, real(l, dp), t, G0_SI * 1.0e6_dp * t, &
                          SHEET * cells * t, modes(real(l, dp), 0.5_dp * GAPS(i))]
          end do
        end do
      end do
    end do
    call save_table('length', 'gap(eV) eta(eV) cells L(A) E(eV) T G(uA/V) GL/W(e2/h) exact_modes', rows)
  end subroutine length_scaling

  subroutine scales()
    ! Table 4, and the lengths and the broadening quoted in Sections 4.1 and 4.3.
    real(dp), parameter :: G(6) = [0.014_dp, 0.017_dp, 0.030_dp, 0.040_dp, 0.053_dp, 1.0_dp]
    real(dp) :: rows(5, 6), low, high, u, m, kt
    integer :: i
    low = 0.0_dp
    high = 10.0_dp
    do i = 1, 40
      u = 0.5_dp * (low + high)
      if (ideal_contacts(u) > 0.01_dp * 4.0_dp / PI) then
        low = u
      else
        high = u
      end if
    end do
    kt = KB_EV * 300.0_dp
    do i = 1, 6
      m = 0.5_dp * G(i)
      ! 1 eV/(e angstrom) = 1e4 V/um; 1 angstrom = 0.1 nm.
      rows(:, i) = [G(i), 0.1_dp * u * HV / m, 1.0e4_dp * PI * m**2 / HV, m / (KB_EV * log(100.0_dp)), exp(-m / kt)]
    end do
    call save_table('material_scales', 'gap(eV) L100(nm) F0(V/um) T100(K) exp(-m/kT)_300K', rows)
    call save_table('method_scales', 'eta(eV) mean_free_path(nm) equal_conductivity_length(nm) thermal_eta(eV)', &
      reshape([0.05_dp, 0.1_dp * HV / 0.1_dp, 0.1_dp * PI * HV / (4.0_dp * 0.05_dp), &
               (PI * 0.25_dp * kt * exp(-0.5_dp / kt))**(1.0_dp / 3.0_dp)], [4, 1]))
  end subroutine scales

end module tb_study
