module tb_exact
  ! Transport through the uniform device without numerical broadening.
  !
  ! At fixed ky the strip is a chain with alternating bonds: t inside each A-B
  ! pair and b = 2|t| cos(ky a/2) between pairs. The lead self-energy then has a
  ! closed form at real energy, so eta is not needed. Only ky with open modes in
  ! both leads carry current; their limits are known exactly.
  use ieee_arithmetic, only: ieee_is_finite
  use tb_params, only: dp, PI, G0_SI, KB_EV, sim_config_t
  use tb_negf,   only: potential_fraction, fermi_window
  implicit none
  private
  public :: run_exact, exact_currents, exact_spectrum, threshold_determinant

  integer, parameter :: NQ = 80            ! quadrature points per dimension
  real(dp), parameter :: BIG = 1.0e100_dp  ! rescale determinants beyond this size
  real(dp), parameter :: TAIL_KT = 40.0_dp ! thermal tail kept beyond the band edge

contains

  function exact_currents(cfg, v) result(current)
    ! Currents in uA at bias v: interband and intraband parts of the ramp, their
    ! sum, the fixed profile and the leading law just above threshold.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: v
    real(dp) :: current(5), node(NQ), weight(NQ), m, kt, inter, intra, fixed, edge

    if (abs(cfg%negf_lead_shift) > 0.0_dp) error stop "task 'exact' supports undoped leads only: set negf_lead_shift = 0"
    call sine_quadrature(node, weight)
    m = 0.5_dp * abs(cfg%gap_delta)
    kt = KB_EV * cfg%temp_k
    ! Interband: valence band of one lead against conduction band of the other.
    edge = max(0.0_dp, 0.5_dp * abs(v) - m)
    inter = window_integral(cfg, v, v, -edge, edge, kt, node, weight)
    ! Intraband: energies beyond both band edges, reached only by thermal tails.
    edge = 0.5_dp * abs(v) + m
    intra = window_integral(cfg, v, v, edge, edge + TAIL_KT * kt, kt, node, weight) &
          + window_integral(cfg, v, v, -edge - TAIL_KT * kt, -edge, kt, node, weight)
    ! Fixed profile: split at the chemical potential, where f_L - f_R is steep.
    edge = max(m, 0.5_dp * abs(v))
    fixed = window_integral(cfg, 0.0_dp, v, m, edge, kt, node, weight) &
          + window_integral(cfg, 0.0_dp, v, -edge, -m, kt, node, weight) &
          + window_integral(cfg, 0.0_dp, v, edge, edge + TAIL_KT * kt, kt, node, weight) &
          + window_integral(cfg, 0.0_dp, v, -edge - TAIL_KT * kt, -edge, kt, node, weight)
    if (.not. ieee_is_finite(inter + intra + fixed)) error stop 'Non-finite current'
    current = 1.0e6_dp * [inter, intra, inter + intra, fixed, onset_law(cfg, v)]
  end function exact_currents

  function exact_spectrum(cfg, v, energy) result(t)
    ! Ramp transmission at bias v on the given energies.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: v, energy(:)
    real(dp) :: t(size(energy)), node(NQ), weight(NQ)
    integer :: i

    call sine_quadrature(node, weight)
    do i = 1, size(energy)
      t(i) = mean_transmission(cfg, energy(i), v, node, weight)
    end do
  end function exact_spectrum

  subroutine run_exact(cfg)
    ! Current sweep, then the ramp spectrum T(E) at bias negf_vmax.
    type(sim_config_t), intent(in) :: cfg
    real(dp) :: v, current(5), energy(cfg%negf_ne), t(cfg%negf_ne)
    integer :: iv, ie, iunit

    current = 0.0_dp
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_exact_iv.dat', status='replace', action='write')
    write(iunit, '(A)') '# V(V) I_interband(uA) I_intraband(uA) I_ramp(uA) I_fixed(uA) onset_law(uA)'
    do iv = 1, cfg%negf_nv
      v = cfg%negf_vmin + (iv - 1) * (cfg%negf_vmax - cfg%negf_vmin) / max(1, cfg%negf_nv - 1)
      current = exact_currents(cfg, v)
      write(iunit, '(ES24.15E3, 5ES18.9E3)') v, current
    end do
    close(iunit)

    energy = [(cfg%negf_emin + (ie - 1) * (cfg%negf_emax - cfg%negf_emin) / max(1, cfg%negf_ne - 1), ie = 1, cfg%negf_ne)]
    t = exact_spectrum(cfg, cfg%negf_vmax, energy)
    open(newunit=iunit, file=trim(cfg%out_prefix)//'_exact_trans.dat', status='replace', action='write')
    write(iunit, '(A,F9.5,A)') '# E(eV) T(E,V) at V = ', cfg%negf_vmax, ' V'
    write(iunit, '(F14.8, ES18.9E3)') (energy(ie), t(ie), ie = 1, cfg%negf_ne)
    close(iunit)
    print '(A,A)', 'Written: ', trim(cfg%out_prefix)//'_exact_iv.dat and _exact_trans.dat'
    print '(A,F7.3,A,2ES14.5,A)', '  at V = ', v, ' V, ramp / fixed current: ', current(3:4), ' uA'
  end subroutine run_exact

  function window_integral(cfg, v_bands, v_mu, lower, upper, kt, node, weight) result(current)
    ! (2e/h) * int T(E) (f_L - f_R) dE in A, energies in eV.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: v_bands, v_mu, lower, upper, kt, node(NQ), weight(NQ)
    real(dp) :: current, energy, half
    integer :: i

    current = 0.0_dp
    half = 0.5_dp * (upper - lower)
    if (half <= 0.0_dp) return
    !$omp parallel do private(energy) reduction(+:current) schedule(dynamic)
    do i = 1, NQ
      energy = 0.5_dp * (upper + lower) + half * node(i)
      current = current + weight(i) * half * mean_transmission(cfg, energy, v_bands, node, weight) &
                * fermi_window(energy, v_mu, kt)
    end do
    !$omp end parallel do
    current = G0_SI * current
  end function window_integral

  function mean_transmission(cfg, energy, v, node, weight) result(t_mean)
    ! Average of T over the transverse zone, restricted to modes open in both leads.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: energy, v, node(NQ), weight(NQ)
    real(dp) :: t_mean, t, m2, q_l, q_r, low, high, y1, y2, y
    integer :: i

    t_mean = 0.0_dp
    t = abs(cfg%t_hop)
    m2 = 0.25_dp * cfg%gap_delta**2
    q_l = (energy - 0.5_dp * v)**2 - m2
    q_r = (energy + 0.5_dp * v)**2 - m2
    if (min(q_l, q_r) <= 0.0_dp) return
    q_l = sqrt(q_l)
    q_r = sqrt(q_r)
    ! A lead mode is open when |t - b| <= q <= t + b.
    low  = max(t - min(q_l, q_r), max(q_l, q_r) - t, 0.0_dp)
    high = min(t + min(q_l, q_r), 2.0_dp * t)
    if (high <= low) return
    y1 = acos(0.5_dp * high / t)
    y2 = acos(0.5_dp * low / t)
    do i = 1, NQ
      y = 0.5_dp * (y1 + y2) + 0.5_dp * (y2 - y1) * node(i)
      t_mean = t_mean + weight(i) * chain_transmission(cfg, energy, v, 2.0_dp * t * cos(y))
    end do
    t_mean = t_mean * (y2 - y1) / PI
  end function mean_transmission

  function chain_transmission(cfg, energy, v, b) result(trans)
    ! T = 4 Im(Sigma_L) Im(Sigma_R) |G_1n|^2, with G_1n from the tridiagonal
    ! determinant. Each step is divided by its bond; log_scale holds the factors
    ! removed when a long forbidden region makes the determinant large.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: energy, v, b
    real(dp) :: trans, m, t, bond, next_bond, v_channel, log_scale
    complex(dp) :: sig_l, sig_r, p_old, p, p_new, diag
    integer :: ix, i, site

    m = 0.5_dp * cfg%gap_delta
    t = abs(cfg%t_hop)
    ! 'held' keeps the channel at its threshold potential while the leads move.
    v_channel = v
    if (cfg%negf_ramp == 'held' .and. abs(v) > 0.0_dp) v_channel = sign(abs(cfg%gap_delta), v)
    sig_l = lead_self_energy(energy - 0.5_dp * v, m, t, b)
    sig_r = lead_self_energy(energy + 0.5_dp * v, -m, t, b)
    p_old = 0.0_dp
    p = 1.0_dp
    bond = 0.0_dp
    log_scale = 0.0_dp
    do ix = 1, cfg%negf_nx_dev
      do i = 1, 4
        site = 4 * (ix - 1) + i
        diag = energy - merge(m, -m, mod(i, 2) == 1) - v_channel * potential_fraction(cfg, ix, i)
        if (site == 1) diag = diag - sig_l
        next_bond = merge(t, b, mod(i, 2) == 1)
        if (site == 4 * cfg%negf_nx_dev) then
          diag = diag - sig_r
          next_bond = 1.0_dp
        end if
        p_new = (diag * p - bond * p_old) / next_bond
        p_old = p
        p = p_new
        bond = next_bond
        if (abs(p) > BIG) then
          log_scale = log_scale + log(BIG)
          p_old = p_old / BIG
          p = p / BIG
        end if
      end do
    end do
    trans = 4.0_dp * aimag(sig_l) * aimag(sig_r) / abs(p)**2 * exp(-2.0_dp * log_scale)
  end function chain_transmission

  pure function lead_self_energy(z, m, t, b) result(sigma)
    ! Retarded root of (z+m) S^2 - (z^2-m^2-t^2+b^2) S + b^2 (z-m) = 0 for a chain
    ! whose surface site has onsite energy -m and couples through bond b.
    real(dp), intent(in) :: z, m, t, b
    complex(dp) :: sigma
    real(dp) :: c1, disc
    c1 = z**2 - m**2 - t**2 + b**2
    disc = max(0.0_dp, 4.0_dp * b**2 * (z**2 - m**2) - c1**2)
    sigma = cmplx(c1 / (2.0_dp * (z + m)), -abs(sqrt(disc) / (2.0_dp * (z + m))), dp)
  end function lead_self_energy

  function onset_law(cfg, v) result(current)
    ! Leading interband current just above threshold, delta = e|V| - gap > 0:
    !   I = (2e/h) 8 tanh(m/2kT) delta^(5/2) / (15 sqrt(3) t sqrt(m) D^2)
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: v
    real(dp) :: current, m, t, delta, det, log_scale

    current = 0.0_dp
    m = 0.5_dp * abs(cfg%gap_delta)
    t = abs(cfg%t_hop)
    delta = abs(v) - 2.0_dp * m
    if (m <= 0.0_dp .or. delta <= 0.0_dp) return
    call threshold_determinant(cfg, v, det, log_scale)
    current = sign(1.0_dp, v) * G0_SI * 8.0_dp * tanh(m / (2.0_dp * KB_EV * cfg%temp_k)) * delta**2.5_dp &
              / (15.0_dp * sqrt(3.0_dp) * t * sqrt(m) * det**2) * exp(-2.0_dp * log_scale)
  end function onset_law

  subroutine threshold_determinant(cfg, v, det, log_scale)
    ! D = det * exp(log_scale): determinant of H/t at E = 0, b = t, e|V| = gap, for
    ! the polarity of v. One lead edge sits on the end sites for one polarity,
    ! which removes both end sites from D.
    type(sim_config_t), intent(in) :: cfg
    real(dp), intent(in) :: v
    real(dp), intent(out) :: det, log_scale
    real(dp) :: det_old, det_new, v0
    integer :: ix, i, site, n
    logical :: trimmed

    v0 = sign(abs(cfg%gap_delta), v)
    trimmed = v * cfg%gap_delta > 0.0_dp
    n = 4 * cfg%negf_nx_dev
    det_old = 0.0_dp
    det = 1.0_dp
    log_scale = 0.0_dp
    do ix = 1, cfg%negf_nx_dev
      do i = 1, 4
        site = 4 * (ix - 1) + i
        if (trimmed .and. (site == 1 .or. site == n)) cycle
        det_new = (0.5_dp * merge(1, -1, mod(i, 2) == 1) * cfg%gap_delta + v0 * potential_fraction(cfg, ix, i)) &
                  / abs(cfg%t_hop) * det - det_old
        det_old = det
        det = det_new
        if (abs(det) > BIG) then
          log_scale = log_scale + log(BIG)
          det_old = det_old / BIG
          det = det / BIG
        end if
      end do
    end do
  end subroutine threshold_determinant

  subroutine sine_quadrature(node, weight)
    ! Gauss-Legendre points s mapped by x = sin(pi s/2), which resolves the
    ! square-root behavior at both ends of every open-mode interval.
    real(dp), intent(out) :: node(NQ), weight(NQ)
    real(dp) :: s, p0, p1, p2, dp1
    integer :: i, j, iter

    do i = 1, NQ
      s = cos(PI * (i - 0.25_dp) / (NQ + 0.5_dp))
      do iter = 1, 50
        p0 = 1.0_dp
        p1 = s
        do j = 2, NQ
          p2 = ((2 * j - 1) * s * p1 - (j - 1) * p0) / j
          p0 = p1
          p1 = p2
        end do
        dp1 = NQ * (s * p1 - p0) / (s**2 - 1.0_dp)
        s = s - p1 / dp1
        if (abs(p1 / dp1) < 1.0e-15_dp) exit
      end do
      node(i) = sin(0.5_dp * PI * s)
      weight(i) = 2.0_dp / ((1.0_dp - s**2) * dp1**2) * 0.5_dp * PI * cos(0.5_dp * PI * s)
    end do
  end subroutine sine_quadrature

end module tb_exact
