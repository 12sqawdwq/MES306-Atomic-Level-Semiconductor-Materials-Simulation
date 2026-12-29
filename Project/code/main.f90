program main
  use tb_params, only: sim_config_t, read_config
  use tb_model,  only: verify_model
  use tb_kubo,   only: run_kubo_greenwood
  use tb_negf,   only: run_negf_transport
  implicit none

  character(len=256) :: cfg_file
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
  case ('kubo')
    call run_kubo_greenwood(cfg)
  case ('negf', 'bias', 'probe', 'channel')
    call run_negf_transport(cfg)
  case ('all')
    call verify_model(cfg)
    call run_kubo_greenwood(cfg)
    call run_negf_transport(cfg)
  case default
    print '(A,A)', 'Unknown task_mode: ', trim(cfg%task_mode)
    stop 1
  end select
end program main
