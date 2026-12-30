program main
  ! Usage: ./tb_transport input.nml
  ! task_mode selects the calculation and its output files (prefix out_prefix):
  !   check_model  gap at K, derivatives and Hermiticity; no files
  !   check_negf   recursive Green function vs full inversion; no files
  !   bands        bands on Gamma-M-K-Gamma, density of states    _bands.dat, _dos.dat
  !   kubo         KG conductivity spectrum                       _kubo.dat
  !   negf         T(E), G, GL/W and fixed-spectrum I-V           _negf_*.dat
  !   bias         T(E,V) and I-V with bands following the bias   _bias_*.dat
  !   channel      T(E), GL/W and Fano factor at bias negf_bias   _channel.dat
  !   resolved     T(ky) at energy negf_emin and bias negf_bias   _resolved.dat
  !   exact        uniform device without broadening              _exact_*.dat
  !   probe        T(E) only                                      _negf_trans.dat
  !   study        every table behind the report (see run_all.sh)  study tables
  !   claims       report numbers recomputed from those tables     no files
  !   all          check_model + kubo + negf
  use tb_params, only: sim_config_t, read_config
  use tb_model,  only: verify_model
  use tb_bands,  only: run_bands
  use tb_kubo,   only: run_kubo_greenwood
  use tb_negf,   only: run_negf_transport, verify_recursion, run_resolved
  use tb_exact,  only: run_exact
  use tb_study,  only: run_study
  use tb_claims, only: check_claims
  implicit none

  character(len=512) :: cfg_file
  type(sim_config_t) :: cfg
  integer :: argc

  argc = command_argument_count()
  if (argc >= 1) then
    call get_command_argument(1, cfg_file)
  else
    cfg_file = 'input_pristine.nml'
  end if

  call read_config(cfg_file, cfg)

  select case (trim(cfg%task_mode))
  case ('check_model')
    call verify_model(cfg)
  case ('check_negf')
    call verify_recursion(cfg)
  case ('bands')
    call run_bands(cfg)
  case ('kubo')
    call run_kubo_greenwood(cfg)
  case ('negf', 'bias', 'probe', 'channel')
    call run_negf_transport(cfg)
  case ('resolved')
    call run_resolved(cfg)
  case ('exact')
    call run_exact(cfg)
  case ('study')
    call run_study(cfg)
  case ('claims')
    call check_claims(cfg)
  case ('all')
    call verify_model(cfg)
    call run_kubo_greenwood(cfg)
    call run_negf_transport(cfg)
  case default
    print '(A,A)', 'Unknown task_mode: ', trim(cfg%task_mode)
    stop 1
  end select
end program main
