# From Project/: gnuplot -c tools/transport.gp 1
if (ARGC != 1 || int(ARG1) < 1 || int(ARG1) > 4) exit error 'Choose figure 1, 2, 3 or 4'
panel = int(ARG1)
array names[4] = ['Kubo–Greenwood conductivity', 'NEGF transmission', 'Current–voltage characteristics', 'Bulk and effective sheet conductivity']
set encoding utf8
set terminal qt size 1440,720 enhanced font 'DejaVu Sans,13' title sprintf('Gnuplot Qt   |   MES306TC   |   %02d   %s',panel,names[panel])
set border lw 1.3 lc rgb '#202832'
set tics in scale 0.85,0.45 textcolor rgb '#202832'
set style line 1 lc rgb '#174576' lw 2.5 pt 7 ps 1.1
set style line 2 lc rgb '#ad3328' lw 2.5 dt (8,4) pt 5 ps 1.1
set style line 3 lc rgb '#00806c' lw 2.5 dt (5,3,1,3)
set style line 4 lc rgb '#174576' lw 2 dt (6,4) pt 6 ps 1.3
set style line 5 lc rgb '#ad3328' lw 2 dt (6,4) pt 4 ps 1.3
set key at screen 0.52,0.965 center top horizontal samplen 3 spacing 1.3
set xlabel 'Energy relative to neutrality  (eV)' offset 0,-0.7
set mxtics 5
set multiplot layout 1,2 margins 0.085,0.975,0.145,0.805 spacing 0.105,0
do for [j=1:2] {
    if (j==2) { unset key }
    material = (j==1 ? 'Pristine graphene' : 'Gapped graphene,  Δ = 1.0 eV')
    stem = 'data/m2/'.(j==1 ? 'pristine' : 'gap1.0')
    labeltext = material
    if (panel==1) { labeltext = (j==1 ? 'Full spectrum' : 'Near charge neutrality') }
    if (panel==3) { labeltext = (j==1 ? 'Signed current' : 'Forward bias') }
    set title (j==1 ? '(a)   ' : '(b)   ').labeltext font 'DejaVu Sans Bold,14' offset 0,0.55
    if (panel==2 || panel==4 || j==2) {
        set logscale y
        set format y '10^{%T}'
        set ytics 10
        set mytics 10
    }
    if (panel==1) {
        set ylabel 'KG conductivity  (e^{2}/h)' offset -0.6,0
        set object 1 rect from -0.5, graph 0 to 0.5, graph 1 behind fc rgb '#eceff3' fs solid noborder
        if (j==1) { set xrange [-5:5]; set xtics 1; set yrange [0:75]; set ytics 10; set mytics 5 }
        if (j==2) { set xrange [-1:1]; set xtics 0.5; set yrange [0.008:35] }
        plot 'data/m2/pristine_KG750_kubo.dat' u 1:4 w l ls 1 t 'Pristine', 'data/m2/gap1.0_KG750_kubo.dat' u 1:4 w l ls 2 t 'Gapped (1.0 eV)'
    }
    if (panel==2) {
        set ylabel 'Transmission  T(E,V)' offset -0.5,0
        set xrange [-2:2]; set xtics 0.5; set yrange [7e-6:1]
        file = stem.'_selected_bias_trans.dat'
        plot for [v in '0 0.5 1.5'] file u 2:($1==real(v)?$3:1/0) w l ls (v eq '0' ? 1 : v eq '0.5' ? 3 : 2) t (v.' V')
    }
    if (panel==3) {
        set xlabel 'Bias  (V)' offset 0,-0.7
        set ylabel 'Current per repeat  (μA)' offset -0.5,0
        if (j==1) { set xrange [-2.1:2.1]; set xtics 0.5; set yrange [-20:20]; set ytics 5; set mytics 5; set zeroaxis lt 1 lc rgb '#b6bec7' }
        if (j==2) { unset zeroaxis; set xrange [0.2:2.05]; set xtics 0.25; set mxtics 5; set yrange [1e-4:30] }
        p = 'data/m2/pristine_selected_bias_iv.dat'
        g = 'data/m2/gap1.0_selected_bias_iv.dat'
        plot p u 1:2 w lp ls 1 t 'Pristine, ramp', p u 1:3 w lp ls 4 t 'Pristine, fixed', g u 1:2 w lp ls 2 dt 1 t 'Gapped, ramp', g u 1:3 w lp ls 5 t 'Gapped, fixed'
    }
    if (panel==4) {
        set ylabel 'Sheet conductivity  (e^{2}/h)' offset -0.5,0
        set xrange [-5:5]; set xtics 1; set yrange [1e-4:130]
        plot stem.'_KG750_kubo.dat' u 1:4 w l ls 1 t 'KG, periodic sheet', stem.'_ky800_negf_cond.dat' u 1:6 w l ls 2 t 'NEGF, effective GL/W'
    }
}
unset multiplot
pause mouse close
