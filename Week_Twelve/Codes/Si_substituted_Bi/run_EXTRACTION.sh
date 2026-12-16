#!/bin/bash

#SBATCH --job-name=extraction    # Job name
#SBATCH --partition=cpu8358      # Partition name, Or cpu6348
#SBATCH --nodes=1                # Number of nodes
#SBATCH --ntasks-per-node=1      #
#SBATCH --qos=300cores           # Quality of Service (QOS) setting
#SBATCH --output=%j.out          # Standard output (%j will be replaced with the job ID)
#SBATCH --error=%j.error         # Standard error (%j will be replaced with the job ID)
#SBATCH --mail-type=ALL
#SBATCH --mail-user=kenan.song@xjtlu.edu.cn

module purge
module load openmpi/4.1.5-gcc-8.5.0-i3c52gf

export OMP_NUM_THREADS=1

input=SiC.scfout

srun ./analysis_example $input > HS.out
