module tb_params
  use ieee_arithmetic, only: ieee_is_finite
  implicit none
  integer, parameter :: dp = selected_real_kind(15, 307)

  ! Fundamental physical constants (SI & eV-Angstrom conversions)
  real(dp), parameter :: PI       = 3.14159265358979323846_dp
  real(dp), parameter :: E_CHARGE = 1.602176634e-19_dp       ! C
  real(dp), parameter :: H_PLANCK = 6.62607015e-34_dp        ! J*s
  real(dp), parameter :: HBAR     = H_PLANCK / (2.0_dp * PI) ! J*s
  real(dp), parameter :: KB_EV    = 8.617333262e-5_dp        ! eV/K
  real(dp), parameter :: G0_SI    = 2.0_dp * E_CHARGE**2 / H_PLANCK ! 2e^2/h in S

  type :: sim_config_t
    character(len=32)  :: task_mode = 'check_model'
    character(len=512) :: out_prefix = '../data/pristine'

    ! Tight-binding graphene parameters
    real(dp) :: a_lat    = 2.46_dp     ! Angstrom
    real(dp) :: t_hop    = -2.7_dp     ! eV (nearest-neighbor hopping)
    real(dp) :: gap_delta = 0.0_dp     ! eV (sublattice staggered potential: +delta/2, -delta/2)

    ! Kubo-Greenwood parameters
    integer  :: kg_nkx   = 400
    integer  :: kg_nky   = 400
    integer  :: kg_ne    = 401
    real(dp) :: kg_emin  = -5.0_dp
    real(dp) :: kg_emax  = 5.0_dp
    real(dp) :: kg_eta   = 0.05_dp     ! eV broadening

    ! NEGF parameters (armchair/zigzag orthogonal strip along x, periodic k_y)
    integer  :: negf_nx_lead   = 1     ! principal layer length in orthogonal cells
    integer  :: negf_nx_dev    = 4     ! central device length in orthogonal cells
    integer  :: negf_ny_cell   = 1     ! transverse width repeat
    integer  :: negf_nky       = 100   ! transverse k_y points
    integer  :: negf_ne        = 401
    real(dp) :: negf_emin      = -5.0_dp
    real(dp) :: negf_emax      = 5.0_dp
    real(dp) :: negf_eta       = 0.025_dp
    real(dp) :: temp_k         = 300.0_dp
    real(dp) :: negf_lead_shift = 0.0_dp  ! eV, rigid shift of both lead bands (contact doping)
    character(len=8) :: negf_ramp = 'atom'  ! channel potential: 'atom' (linear), 'layer' (per cell)
                                            ! or 'held' (task 'exact': linear, frozen at e|V| = gap)
    real(dp) :: negf_bias      = 0.0_dp   ! V, the one bias of tasks 'channel' and 'resolved'
    integer  :: negf_nv        = 101      ! bias sweep of tasks 'negf', 'bias' and 'exact'
    real(dp) :: negf_vmin      = -2.0_dp
    real(dp) :: negf_vmax      = 2.0_dp
  end type sim_config_t

contains

  subroutine read_config(filename, cfg)
    character(len=*), intent(in) :: filename
    type(sim_config_t), intent(out) :: cfg

    character(len=32)  :: task_mode
    character(len=512) :: out_prefix
    real(dp) :: a_lat, t_hop, gap_delta
    integer  :: kg_nkx, kg_nky, kg_ne
    real(dp) :: kg_emin, kg_emax, kg_eta
    integer  :: negf_nx_lead, negf_nx_dev, negf_ny_cell, negf_nky, negf_ne, negf_nv
    real(dp) :: negf_emin, negf_emax, negf_eta, temp_k, negf_vmin, negf_vmax
    real(dp) :: negf_lead_shift, negf_bias
    character(len=8) :: negf_ramp
    integer  :: u, ios
    character(len=200) :: msg
    real(dp), parameter :: UNSET = -huge(1.0_dp)

    namelist /sim_params/ task_mode, out_prefix, a_lat, t_hop, gap_delta, &
         kg_nkx, kg_nky, kg_ne, kg_emin, kg_emax, kg_eta, &
         negf_nx_lead, negf_nx_dev, negf_ny_cell, negf_nky, negf_ne, &
         negf_emin, negf_emax, negf_eta, temp_k, negf_nv, negf_vmin, negf_vmax, &
         negf_lead_shift, negf_ramp, negf_bias

    ! Defaults
    task_mode    = cfg%task_mode
    out_prefix   = cfg%out_prefix
    a_lat        = cfg%a_lat
    t_hop        = cfg%t_hop
    gap_delta    = cfg%gap_delta
    kg_nkx       = cfg%kg_nkx
    kg_nky       = cfg%kg_nky
    kg_ne        = cfg%kg_ne
    kg_emin      = cfg%kg_emin
    kg_emax      = cfg%kg_emax
    kg_eta       = cfg%kg_eta
    negf_nx_lead = cfg%negf_nx_lead
    negf_nx_dev  = cfg%negf_nx_dev
    negf_ny_cell = cfg%negf_ny_cell
    negf_nky     = cfg%negf_nky
    negf_ne      = cfg%negf_ne
    negf_emin    = cfg%negf_emin
    negf_emax    = cfg%negf_emax
    negf_eta     = cfg%negf_eta
    temp_k       = cfg%temp_k
    negf_nv      = cfg%negf_nv
    ! Values left at UNSET were not given in the input file.
    negf_vmin    = UNSET
    negf_vmax    = UNSET
    negf_lead_shift = cfg%negf_lead_shift
    negf_ramp    = cfg%negf_ramp
    negf_bias    = UNSET

    open(newunit=u, file=trim(filename), status='old', action='read', iostat=ios)
    if (ios /= 0) then
      print '(A,A)', 'Error: cannot open config file ', trim(filename)
      stop 1
    end if
    read(u, nml=sim_params, iostat=ios, iomsg=msg)
    if (ios /= 0) then
      print '(A,A)', 'Error: failed reading &sim_params: ', trim(msg)
      close(u)
      stop 1
    end if
    close(u)

    if (.not. all(ieee_is_finite([negf_vmin, negf_vmax, negf_bias]))) error stop 'Input values must be finite numbers'
    if (task_mode == 'channel' .or. task_mode == 'resolved') then
      if (negf_bias <= UNSET .and. max(negf_vmin, negf_vmax) > UNSET) error stop &
        "tasks 'channel' and 'resolved' use negf_bias, not negf_vmin or negf_vmax"
    end if
    if (negf_vmin <= UNSET) negf_vmin = cfg%negf_vmin
    if (negf_vmax <= UNSET) negf_vmax = cfg%negf_vmax
    if (negf_bias <= UNSET) negf_bias = cfg%negf_bias

    cfg%task_mode    = task_mode
    cfg%out_prefix   = out_prefix
    cfg%a_lat        = a_lat
    cfg%t_hop        = t_hop
    cfg%gap_delta    = gap_delta
    cfg%kg_nkx       = kg_nkx
    cfg%kg_nky       = kg_nky
    cfg%kg_ne        = kg_ne
    cfg%kg_emin      = kg_emin
    cfg%kg_emax      = kg_emax
    cfg%kg_eta       = kg_eta
    cfg%negf_nx_lead = negf_nx_lead
    cfg%negf_nx_dev  = negf_nx_dev
    cfg%negf_ny_cell = negf_ny_cell
    cfg%negf_nky     = negf_nky
    cfg%negf_ne      = negf_ne
    cfg%negf_emin    = negf_emin
    cfg%negf_emax    = negf_emax
    cfg%negf_eta     = negf_eta
    cfg%temp_k       = temp_k
    cfg%negf_nv      = negf_nv
    cfg%negf_vmin    = negf_vmin
    cfg%negf_vmax    = negf_vmax
    cfg%negf_lead_shift = negf_lead_shift
    cfg%negf_ramp    = negf_ramp
    cfg%negf_bias    = negf_bias

    if (.not. all(ieee_is_finite([a_lat, t_hop, gap_delta, kg_emin, kg_emax, kg_eta, negf_emin, negf_emax, &
        negf_eta, temp_k, negf_vmin, negf_vmax, negf_lead_shift, negf_bias]))) error stop 'Input values must be finite numbers'
    if (cfg%a_lat <= 0) error stop 'a_lat must be positive'
    if (abs(cfg%t_hop) <= 0) error stop 't_hop must be nonzero'
    if (cfg%kg_nkx < 1 .or. cfg%kg_nky < 1 .or. cfg%kg_ne < 1) error stop 'KG grids need at least one point'
    if (cfg%kg_ne > 1 .and. cfg%kg_emax <= cfg%kg_emin) error stop 'kg_emax must exceed kg_emin'
    if (cfg%kg_eta <= 0) error stop 'kg_eta must be positive'
    ! Only the task 'exact' works without broadening; it ignores negf_eta.
    if (cfg%negf_eta < 0 .or. (cfg%negf_eta <= 0 .and. cfg%task_mode /= 'exact')) &
      error stop "negf_eta must be positive (0 is allowed for task 'exact')"
    if (cfg%negf_nx_dev < 1 .or. cfg%negf_nky < 1 .or. cfg%negf_ne < 1 .or. cfg%negf_nv < 1) &
      error stop 'negf_nx_dev, negf_nky, negf_ne and negf_nv must be at least 1'
    if (cfg%temp_k <= 0) error stop 'temp_k must be positive'
    ! The lead and device use one fixed four-atom cell; reject settings it cannot honor.
    if (cfg%negf_nx_lead /= 1) error stop 'negf_nx_lead: only 1 is supported'
    if (cfg%negf_ny_cell /= 1) error stop 'negf_ny_cell: only 1 is supported'
    if (cfg%negf_ne > 1 .and. cfg%negf_emax <= cfg%negf_emin) error stop 'negf_emax must exceed negf_emin'
    select case (cfg%negf_ramp)
    case ('layer', 'atom')
    case ('held')
      if (cfg%task_mode /= 'exact') error stop "negf_ramp = 'held' needs task 'exact'"
    case default
      error stop "negf_ramp: use 'layer', 'atom' or 'held'"
    end select
  end subroutine read_config

end module tb_params
