module tb_kubo
  use tb_params, only: dp, sim_config_t
  implicit none

contains

  subroutine run_kubo_greenwood(cfg)
    type(sim_config_t), intent(in) :: cfg
    print '(A,A)', 'Kubo-Greenwood module stub ready for prefix: ', trim(cfg%out_prefix)
  end subroutine run_kubo_greenwood

end module tb_kubo
