module tb_negf
  use tb_params, only: dp, sim_config_t
  implicit none

contains

  subroutine run_negf_transport(cfg)
    type(sim_config_t), intent(in) :: cfg
    print '(A,A)', 'NEGF transport module stub ready for prefix: ', trim(cfg%out_prefix)
  end subroutine run_negf_transport

end module tb_negf
