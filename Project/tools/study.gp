# From Project/:  for n in $(seq 1 19); do gnuplot -c tools/study.gp $n; done
#                 gnuplot -c tools/study.gp N qt    opens figure N in a Gnuplot window
# Blue is pristine and red is gapped (1 eV) wherever materials are compared.
if (ARGC < 1 || int(ARG1) < 1 || int(ARG1) > 19) exit error 'Choose figure 1 to 19'
n = int(ARG1)
set encoding utf8
set minussign
if (ARG2 eq 'qt') {
    set terminal qt size 1440,(n==9 ? 1200 : 620) enhanced font 'Nimbus Sans,14' title sprintf('MES306TC   |   Figure %d', n)
} else {
    set terminal pdfcairo size 17cm,(n==1 ? 5.0 : n==9 ? 13.5 : 7.2)*1cm enhanced font 'Nimbus Sans,9' fontscale 0.93 lw 1.1
    set output sprintf('figures/study/fig%d.pdf', n)
}
D = 'data/study/'
B = '#0b4a8f'; R = '#c0392b'; K = '#30363d'; S = '#6b747d'
C1 = '#1b9e77'; C2 = '#7b5aa6'; C3 = '#d98200'; C4 = '#444b52'
hv = sqrt(3)/2*2.46*2.7
set border lw 1 lc rgb K
set tics in scale 0.7,0.35 textcolor rgb K
set key samplen 2 spacing 1.1 font ',8.7'
ta(s) = '{/:Bold a}   '.s
tb(s) = '{/:Bold b}   '.s
shared = (n==10 || n==12 || n==15 || n==18)
if (n==9) {
    set multiplot layout 2,2 margins .125,.975,.105,.93 spacing .145,.17
}
if (n>=10 || n==3) {
    set multiplot layout 1,2 margins .13,.975,(shared?.27:.185),.88 spacing .15,0
}
if (n==2 || (n>=4 && n<=8)) {
    set multiplot layout 1,2 margins .10,.985,.185,.915 spacing .125,0
}
# Atoms (x, y, sublattice) and bonds of the strip in Fig. 1, in bond lengths
$AT << EOD
0.000 0.000 1
1.500 0.866 1
0.000 1.732 1
1.500 2.598 1
3.000 0.000 1
4.500 0.866 1
3.000 1.732 1
4.500 2.598 1
6.000 0.000 1
7.500 0.866 1
6.000 1.732 1
7.500 2.598 1
9.000 0.000 1
10.500 0.866 1
9.000 1.732 1
10.500 2.598 1
-0.500 0.866 2
-0.500 2.598 2
1.000 0.000 2
2.500 0.866 2
1.000 1.732 2
2.500 2.598 2
4.000 0.000 2
5.500 0.866 2
4.000 1.732 2
5.500 2.598 2
7.000 0.000 2
8.500 0.866 2
7.000 1.732 2
8.500 2.598 2
10.000 0.000 2
10.000 1.732 2
EOD
$BO << EOD
0.000 0.000 -0.500 0.866
0.000 0.000 1.000 0.000
1.500 0.866 -0.500 -0.866
1.500 0.866 1.000 0.000
1.500 0.866 -0.500 0.866
0.000 1.732 -0.500 -0.866
0.000 1.732 -0.500 0.866
0.000 1.732 1.000 0.000
1.500 2.598 -0.500 -0.866
1.500 2.598 1.000 0.000
3.000 0.000 -0.500 0.866
3.000 0.000 1.000 0.000
4.500 0.866 -0.500 -0.866
4.500 0.866 1.000 0.000
4.500 0.866 -0.500 0.866
3.000 1.732 -0.500 -0.866
3.000 1.732 -0.500 0.866
3.000 1.732 1.000 0.000
4.500 2.598 -0.500 -0.866
4.500 2.598 1.000 0.000
6.000 0.000 -0.500 0.866
6.000 0.000 1.000 0.000
7.500 0.866 -0.500 -0.866
7.500 0.866 1.000 0.000
7.500 0.866 -0.500 0.866
6.000 1.732 -0.500 -0.866
6.000 1.732 -0.500 0.866
6.000 1.732 1.000 0.000
7.500 2.598 -0.500 -0.866
7.500 2.598 1.000 0.000
9.000 0.000 -0.500 0.866
9.000 0.000 1.000 0.000
10.500 0.866 -0.500 -0.866
10.500 0.866 -0.500 0.866
9.000 1.732 -0.500 -0.866
9.000 1.732 -0.500 0.866
9.000 1.732 1.000 0.000
10.500 2.598 -0.500 -0.866
EOD

if (n == 1) {
    set multiplot
    unset border; unset tics; unset key
    # a: lattice, one four-atom cell, leads
    set origin 0,0; set size 0.40,1; set margins 1,1,1,2
    set title '{/:Bold a}   Strip geometry' offset 0,-0.4
    set xrange [-1.2:11.2]; set yrange [-1.9:4.2]
    s3 = sqrt(3)
    set object 1 rect from -1.2,-0.45 to 2.0,3.05 fc rgb '#e9edf1' fs solid noborder behind
    set object 2 rect from 8.0,-0.45 to 11.2,3.05 fc rgb '#e9edf1' fs solid noborder behind
    set object 3 rect from 2.75,0.43 to 5.75,2.17 fs empty border lc rgb K lw 1.2 dt 2 front
    set label 1 'lead' at 0.4,3.4 center; set label 2 'lead' at 9.6,3.4 center
    set label 3 'channel: N cells' at 5,3.4 center
    set arrow 1 from 2.75,-0.75 to 5.75,-0.75 heads size 0.15,20 lw 1.2 lc rgb K
    set label 4 'cell: √3 a' at 4.25,-1.25 center
    set arrow 2 from 6.15,0.43 to 6.15,2.17 heads size 0.15,20 lw 1.2 lc rgb K front
    set label 5 'W = a' at 6.35,1.3 left front boxed; set style textbox opaque noborder margins 0.3,0.3
    set label 6 'x' at 1.35,-1.25; set arrow 3 from 0,-1.25 to 1.2,-1.25 size 0.18,20 lw 1.2 lc rgb K
    plot $BO u 1:2:3:4 w vectors nohead lw 1.1 lc rgb S, $AT u 1:($3==1?$2:NaN) w p pt 7 ps 0.55 lc rgb K, \
         $AT u 1:($3==2?$2:NaN) w p pt 7 ps 0.55 lc rgb 'white', $AT u 1:($3==2?$2:NaN) w p pt 6 ps 0.55 lw 1.2 lc rgb K
    unset label; unset arrow; unset object
    # b: ramp at eV > gap;  c: neutral channel between doped leads
    set yrange [-1.75:1.75]; set xrange [-1.1:2.1]
    do for [p=1:2] {
        set origin (p==1 ? 0.40 : 0.71),0; set size 0.29,1
        set title (p==1 ? '{/:Bold b}   Ramp, eV > Δ' : '{/:Bold c}   Doped leads, V = 0') offset 0,-0.4
        U(x) = p==1 ? (x<0 ? 0.75 : x>1 ? -0.75 : 0.75-1.5*x) : (x<0 || x>1 ? -1.0 : 0)
        g = 0.5
        if (p==1) {
            set object 1 rect from -1.1,-0.25 to 2.1,0.25 fc rgb '#f6dfb8' fs solid noborder behind
            set arrow 1 from -0.35,0 to 1.35,0 size 0.12,20 lw 1.6 lc rgb R front
            set label 1 'μ_L' at -1.05,0.75 front; set label 2 'μ_R' at 1.68,-0.75 front
            set label 3 'open window' at 1.0,0.42 left font ',8' front
            set arrow 2 from -0.6,0.75 to -0.05,0.75 nohead dt 2 lc rgb B front
            set arrow 3 from 1.05,-0.75 to 1.6,-0.75 nohead dt 2 lc rgb B front
        } else {
            unset object 1; unset arrow 1; unset label
            set arrow 2 from -0.8,0 to 2.1,0 nohead dt 2 lc rgb B front
            set arrow 3 from 0.5,-0.5 to 0.5,0.5 heads size 0.1,20 lc rgb K front
            set label 1 'μ' at -1.05,0 front; set label 2 'Δ = 2m' at 0.55,0.27 front font ',8'
            set label 3 'evanescent' at 0.5,0.8 center font ',8' front
        }
        set samples 1200
        plot '+' u 1:(U($1)-g):(-1.75) w filledcurves fc rgb '#cfd8e2' notitle, '+' u 1:(U($1)+g):(1.75) w filledcurves fc rgb '#edf0f3' notitle, \
             U(x)-g w l lw 1.4 lc rgb K, U(x)+g w l lw 1.4 lc rgb K
    }
}
if (n == 2) {
    set xlabel 'Fermi energy (eV)'; set xrange [-3.6:3.6]; set xtics 1
    set title ta('Kubo–Greenwood, η = 50 meV') offset 0,-0.6
    set ylabel 'σ_{KG}  (e^{2}/h)' offset 1; set yrange [0:80]; set key top center
    plot D.'kg_pristine_50meV.dat' u 1:2 w l lw 1.8 lc rgb B t 'Pristine', D.'kg_gapped_50meV.dat' u 1:2 w l lw 1.8 dt 2 lc rgb R t 'Gapped, Δ = 1 eV'
    set title tb('NEGF, uniform device, L = 1.70 nm') offset 0,-0.6
    c = 8*sqrt(3)
    set xrange [-3:3]; set ylabel 'σ_{NEGF} = GL/W  (e^{2}/h)' offset 1; set yrange [0:18]
    plot D.'trans_pristine.dat' u 1:(c*$4) w l lw 1.8 lc rgb B notitle, D.'trans_gapped.dat' u 1:(c*$4) w l lw 1.8 dt 2 lc rgb R notitle, \
         D.'trans_pristine.dat' u 1:(c*$2) every 10 w p pt 6 ps 0.45 lc rgb B t 'Pristine, η = 25 meV', D.'trans_gapped.dat' u 1:(c*$2) every 10 w p pt 4 ps 0.45 lc rgb R t 'Gapped, η = 25 meV'
}
if (n == 3) {
    file = D.'gap_sweep.dat'
    array pristine[6]
    do for [i=2:6] {
        stats file using i every ::0::0 nooutput
        pristine[i] = STATS_min
    }
    set xlabel 'Gap Δ (eV)'; set xrange [-.02:1.02]; set xtics .2
    set yrange [0:1.06]; set ytics .2; set ylabel 'Fraction of pristine value'
    set title ta('Conductivity at 1 eV'); set key at graph .08,.03 bottom left Right
    plot file u 1:($2/pristine[2]) w lp pt 7 lw 1.6 lc rgb B t 'KG', '' u 1:($3/pristine[3]) w lp pt 4 dt 2 lw 1.6 lc rgb R t 'NEGF'
    set title tb('Transmission and current at 1.5 V'); unset ylabel; set key bottom left Right
    plot file u 1:($4/pristine[4]) w lp pt 9 lw 1.6 lc rgb K t 'T(0), ramp', '' u 1:($6/pristine[6]) w lp pt 4 dt 2 lw 1.6 lc rgb B t 'I, fixed', '' u 1:($5/pristine[5]) w lp pt 7 lw 1.6 lc rgb R t 'I, ramp'
}
if (n == 4) {
    set title ta('KG at neutrality') offset 0,-0.6
    set logscale xy; set xrange [8:150]; set yrange [4e-4:3e4]; set format y '10^{%T}'
    set xlabel 'Broadening η (meV)'; set ylabel 'σ_{KG}(0)  (e^{2}/h)' offset 0.6; set key left top Left reverse
    set xtics (10,20,50,100)
    plot D.'kg_neutrality.dat' u ($2*1e3):($1==0?$3:NaN) w p pt 7 ps 0.8 lc rgb B t 'Pristine', 4/pi w l lc rgb B dt 2 t '4/π', \
         '' u ($2*1e3):($1==1?$3:NaN) w p pt 5 ps 0.8 lc rgb R t 'Gapped, Δ = 1 eV', 4/pi/(1+(500./x)**2) w l lc rgb R dt 2 t '(4/π) / [1 + (m/η)^{2}]'
    set title tb('NEGF, gapped uniform device') offset 0,-0.6
    unset logscale; set logscale y; set xrange [0:1.2]; set yrange [1e-15:10]; set ytics 1e-15,1e3,1; set xtics 0.2; set key inside right bottom noreverse Right
    set xlabel 'Fermi energy (eV)'; set ylabel 'Transmission per period' offset 0.6
    plot D.'trans_gapped.dat' u 1:($5>0?$5:NaN) w l lw 5 lc rgb '#e9b9b3' t 'η = 0', '' u 1:2 w l lw 1.6 lc rgb C3 t 'η = 25 meV', \
         '' u 1:3 w l dt 4 lw 1.6 lc rgb C1 t '1 meV', '' u 1:4 w l dt 2 lw 1.6 lc rgb C2 t '1 μeV'
}
if (n == 5) {
    set title ta('Pristine channel, doped leads') offset 0,-0.6
    set logscale x 2; set xrange [1.4:66]; set yrange [0.95:1.32]; set key right bottom
    set xlabel 'Channel length L (nm)'; set ylabel 'GL/W  (e^{2}/h)' offset 1; set format x '%g'
    c(s,j) = sprintf('<awk ''$1==0 && $2==%s {print $4/10, $%d}'' %scontacts.dat', s, j, D)
    plot 4/pi w l dt 2 lw 1.4 lc rgb K t '4/π', c('-0.5',6) w lp pt 7 ps 0.7 lc rgb C1 t 'lead shift −0.5 eV', \
         c('-1',6) w lp pt 5 ps 0.7 lc rgb C2 t '−1.0 eV', c('-1.5',6) w lp pt 9 ps 0.8 lc rgb C3 t '−1.5 eV'
    set title tb('Gapped, relative to ideal leads') offset 0,-0.6
    unset logscale; set logscale x; set xrange [0.1:70]; set yrange [0.4:1.9]; set key left top
    set xlabel 'u = mL/ħv'; set ylabel 'GL/W ratio' offset 1; set xtics (0.1,0.3,1,3,10,30)
    g(d) = sprintf('<awk ''$1==%s'' %scontacts.dat', d, D)
    plot 1 w l dt 2 lw 1.4 lc rgb K notitle, g('0.1') u 5:($6/$8) w p pt 6 ps 0.8 lc rgb C1 t 'Δ = 0.1 eV', \
         g('0.2') u 5:($6/$8) w p pt 4 ps 0.8 lc rgb C2 t '0.2 eV', g('0.4') u 5:($6/$8) w p pt 8 ps 0.9 lc rgb C3 t '0.4 eV', \
         g('1') u 5:($6/$8) w p pt 7 ps 0.8 lc rgb R t '1 eV', g('1') u 5:($9/$8) w l lw 1.4 lc rgb R t '1 eV, finite doping'
}
if (n == 6) {
    set xlabel 'Energy (eV)'; set ylabel 'T(E,V) per period' offset 0.6
    set logscale y; set xrange [-2:2]; set xtics 1; set yrange [1e-5:3]; set format y '10^{%T}'
    set key at graph 0.62,0.33 right top
    do for [p=1:2] {
        set title (p==1 ? ta('Pristine') : tb('Gapped, Δ = 1 eV')) offset 0,-0.6
        f = D.(p==1 ? 'spectra_pristine.dat' : 'spectra_gapped.dat')
        if (p==2) { unset key }
        plot f u 1:($2>0?$2:NaN) w l lw 1.6 lc rgb C4 t '0 V', f u 1:($3>0?$3:NaN) w l lw 1.6 dt 5 lc rgb C1 t '0.5 V', \
             f u 1:($5>0?$5:NaN) w l lw 1.6 dt 2 lc rgb C2 t '1.5 V', f u 1:($6>0?$6:NaN) w l lw 1.6 dt 4 lc rgb C3 t '2.0 V'
    }
}
if (n == 7) {
    set title ta('Midgap transmission') offset 0,-0.6
    set xlabel 'Channel length L (nm)'; set ylabel 'T(0,V) / T_{LZ}' offset 1
    set logscale x 2; set format x '%g'; set xrange [1.4:17]; set yrange [0.5:3.6]; set key top right maxrows 5
    z(d,s) = sprintf('<awk ''$1==%s && $2==0 {print $3*sqrt(3)*0.246*%g, $6/$8, $7/$8}'' %szener.dat', d, s, D)
    plot 1 w l dt 2 lw 1.4 lc rgb K notitle, z('0',0.94) u 1:2 w p pt 7 ps 0.6 lc rgb B t 'Pristine', \
         z('0.4',1) u 1:2 w p pt 9 ps 0.7 lc rgb C3 t 'Δ = 0.4 eV, +V', z('0.4',1) u 1:3 w p pt 8 ps 0.7 lc rgb C3 t '−V', \
         z('1',1.06) u 1:2 w p pt 5 ps 0.6 lc rgb R t 'Δ = 1 eV, +V', z('1',1.06) u 1:3 w p pt 4 ps 0.6 lc rgb R t '−V'
    set title tb('Onset, Δ = 1 eV') offset 0,-0.6
    set xlabel 'e|V| − Δ (meV)'; set ylabel 'Interband current (μA)' offset 0.6
    unset logscale; set logscale xy; set xrange [0.008:400]; set yrange [1e-19:10]; set format xy '10^{%T}'; set ytics 1e3; set key inside right bottom maxrows auto
    o(N,s) = sprintf('<awk ''$1==%d && $3*(%d)>0'' %sonset.dat', N, s, D)
    abs1(v) = v<0 ? -v : v
    plot o(4,1) u ($2*1e3):(abs1($4)) w p pt 7 ps 0.5 lc rgb C1 t 'N = 4', o(8,1) u ($2*1e3):(abs1($4)) w p pt 5 ps 0.5 lc rgb C2 t '8', \
         o(16,1) u ($2*1e3):(abs1($4)) w p pt 9 ps 0.6 lc rgb C3 t '16', o(32,1) u ($2*1e3):(abs1($4)) w p pt 13 ps 0.6 lc rgb C4 t '32', \
         for [N in '4 8 16 32'] o(int(N),1) u ($2*1e3):(abs1($8)) w l lw 1 lc rgb K t (N eq '4' ? 'law, no fit' : '')
}
if (n == 8) {
    set xlabel 'Bias (V)'; set ylabel 'Current per period (μA)' offset 1
    set title ta('Linear scale') offset 0,-0.6
    set xrange [0:2]; set yrange [0:22]; set key top left
    P = D.'iv_pristine.dat'; Q = D.'iv_gapped.dat'
    # Ramp current with the closely spaced points above threshold from onset.dat
    F = sprintf('<(awk ''!/#/ {print $1, $4}'' %siv_gapped.dat; awk ''$1==4 && $3>0 {print $3, $6}'' %sonset.dat) | sort -g', D, D)
    plot P u 1:5 w l dt 2 lw 1.6 lc rgb B t 'Pristine, fixed', P u 1:4 w l lw 1.8 lc rgb B t 'Pristine, ramp', \
         Q u 1:5 w l dt 2 lw 1.6 lc rgb R t 'Gapped, fixed', Q u 1:4 w l lw 1.8 lc rgb R t 'Gapped, ramp'
    set title tb('Logarithmic scale') offset 0,-0.6
    set logscale y; set yrange [1e-11:1e6]; set format y '10^{%T}'; set ytics 1e2; set key top left Left reverse
    set arrow 1 from 1, graph 0 to 1, graph .79 nohead dt 3 lw 1.2 lc rgb S
    set label 1 'eV = Δ' at 1.05,1e-7 left tc rgb K font ',8.5'
    plot P u 1:4 w l lw 1.8 lc rgb B notitle, Q u 1:($1>0.02?$5:NaN) w l dt 2 lw 1.6 lc rgb R notitle, F u 1:($1>0.02?$2:NaN) w l lw 1.8 lc rgb R notitle, \
         D.'iv_gapped_25meV.dat' u 1:3 w p pt 6 ps 0.7 lc rgb R t 'Fixed, η = 25 meV', '' u 1:2 w p pt 5 ps 0.6 lc rgb R t 'Ramp, η = 25 meV'
}
if (n >= 9) {
    set key opaque
    if (shared) { set key maxrows 1 }
    gapcolor(i) = (i==1 ? B : i==2 ? C1 : i==3 ? C3 : R)
    set style line 1 lc rgb B lw 1.8 pt 7 ps .7
    set style line 2 lc rgb '#087252' lw 1.6 dt 1 pt 9 ps .7
    set style line 3 lc rgb R lw 1.6 dt 2 pt 5 ps .7
    gtitle(i) = word('Pristine 0.4 1.0',i).(i==1 ? '' : ' eV')
}
if (n==9) {
    set title ta('Full band path'); set ylabel 'Energy (eV)'; set xlabel 'Wavevector'; unset key
    set xtics ('Γ' 0,'M' .5,'K' .5+sqrt(1./12),'Γ' .5+sqrt(1./12)+sqrt(1./3)); set grid xtics
    plot D.'bands.dat' u 1:4 w l ls 1, '' u 1:(-$4) w l ls 1
    set xtics autofreq; unset grid
    set title tb('Near the valley'); set xlabel 'Distance from K (units of |b_1|)'; set xrange [-.055:.055]; set yrange [-1.7:1.7]; set key top center horizontal
    plot for [i=1:3] D.'bands.dat' u ($1-.5-sqrt(1./12)):(column(i+3)) w l ls i t gtitle(i), for [i=1:3] '' u ($1-.5-sqrt(1./12)):(-column(i+3)) w l ls i notitle
    set title '{/:Bold c}   Full density of states'; set xlabel 'Energy (eV)'; set ylabel 'States / (eV cell)'; set xrange [-9:9]; set yrange [0:*]; unset key
    plot D.'dos.dat' u 1:2 w l ls 1
    set title '{/:Bold d}   Density near the gap'; set xrange [-1.2:1.2]
    plot for [i=1:3] D.'dos.dat' u 1:(column(i+1)) w histeps ls i
}
if (n==10) {
    do for [i=1:2] {
        set title (i==1 ? ta('Pristine') : tb('Gap = 1 eV')); set xlabel 'Fermi energy (eV)'; set ylabel 'η σ_{xx} (eV × e²/h)'; set xrange [-5:5]
        if (i==1) { set key at screen .5,.055 center center vertical } else { unset key }
        plot for [j=1:3] D.sprintf('kg_%s_%smeV.dat',word('pristine gapped',i),word('100 50 12.5',j)) u 1:($2*real(word('100 50 12.5',j))/1000) w l ls j t word('100 50 12.5',j).' meV'
    }
}
if (n==11) {
    set xrange [0:7.4]
    set xlabel 'Length (nm)'; set yrange [0:*]; set title ta('Modes reaching the drain'); set ylabel 'Transmission at 1 eV'; set key left bottom
    L(g,e)=sprintf('<awk ''$1==%g && $2==%g && $5==1'' %slength.dat',g,e,D)
    plot for [g=0:1] L(g,1e-6) u ($4/10):6 w lp ls (1+2*g) t (g?'Gapped':'Pristine'), for [g=0:1] L(g,.025) u ($4/10):6 w lp pt 4 dt 3 lc rgb (g?R:B) t (g?'Gapped, 25 meV':'Pristine, 25 meV')
    set title tb('Conductance times L/W'); set ylabel 'GL/W (e²/h)'; unset key
    plot for [g=0:1] L(g,1e-6) u ($4/10):8 w lp ls (1+2*g), for [g=0:1] L(g,.025) u ($4/10):8 w lp pt 4 dt 3 lc rgb (g?R:B)
}
if (n==12) {
    set xlabel 'Transverse momentum  k_y a / (2π)'; set ylabel 'Mode transmission'; set title ta('Full transverse zone'); set key at screen .5,.055 center center vertical
    set yrange [0:1.04]; set xtics .2
    plot for [i=1:3] D.'resolved.dat' u 1:(column(i+1)) w l ls i t gtitle(i)
    set title tb('One valley'); set xrange [.26:.41]; set xtics .03; unset key
    plot for [i=1:3] D.'resolved.dat' u 1:(column(i+1)) w l ls i
}
if (n==13) {
    set xlabel 'Length (nm)'; set logscale x 2; set format x '%g'; set title ta('Neutral channel'); set ylabel 'GL/W (e²/h)'; set logscale y; set format y '10^{%T}'; set yrange [1e-5:3]; set ytics 10; set key bottom left
    C(g)=sprintf('<awk ''$1==%g && $2==-1 && $3<=16'' %scontacts.dat',g,D)
    plot for [i=1:4] C(real(word('0 0.1 0.4 1',i))) u ($4/10):6 w lp pt i+3 lc rgb gapcolor(i) t word('0 0.1 0.4 1',i).' eV'
    unset logscale y; set ytics autofreq; set format y '%g'; set title tb('Partition noise'); set ylabel 'Fano factor'; set yrange [0:1.08]; unset key
    set arrow from graph 0, first 1./3 to graph 1, first 1./3 nohead dt 3 lw 1.8 lc rgb S back
    plot for [i=1:4] C(real(word('0 0.1 0.4 1',i))) u ($4/10):7 w lp pt i+3 lc rgb gapcolor(i)
}
if (n==14) {
    S(g,v)=sprintf('<awk ''$1==%g && $3==%g'' %sthermal.dat',g,v,D)
    set xlabel 'Temperature (K)'; set ylabel 'Interband current (μA)'; set title ta('Interband, 0.5 V'); set key center left; set xrange [90:360]
    plot for [i=1:2] S(real(word('0 0.1',i)),.5) u 2:4 w lp pt i+3 lc rgb gapcolor(i) t word('Pristine 0.1',i).(i==2?' eV':'')
    set title tb('Intraband, 0.5 V'); set ylabel 'Intraband current (nA)'; set key top left
    plot for [i=1:2] S(real(word('0 0.1',i)),.5) u 2:($5*1000) w lp pt i+3 lc rgb gapcolor(i) t word('Pristine 0.1',i).(i==2?' eV':'')
}
if (n==15) {
    set title ta('Leakage at 0.75 V'); set xlabel 'η (eV)'; set ylabel 'Gapped ramp current (μA)'; set logscale xy; set format xy '10^{%T}'; set key top left
    plot D.'iv_subgap.dat' u 1:3 w lp ls 3 notitle
    unset logscale y; set format y '%g'; set title tb('At 1.5 V, per-cell ramp'); set ylabel 'Current (μA)'; set key at screen .5,.055 center center vertical
    H(g)=sprintf('<awk ''$1==%d && $3==2000 && $4==401'' %sbroadening_1500mV.dat',g,D)
    plot for [g=0:1] H(g) u 2:9 w lp ls (1+2*g) t (g?'Gapped, ramp':'Pristine, ramp'), for [g=0:1] H(g) u 2:10 w lp pt 4 dt 3 lc rgb (g?R:B) t (g?'Gapped, fixed':'Pristine, fixed')
}
if (n==16) {
    set title ta('Field profile at midgap'); set xlabel 'Bias magnitude (V)'; set ylabel 'T(+V) / T(−V)'; set key center left
    Z(r)=sprintf('<awk ''$1==1 && $2==%d && $3==4'' %szener.dat',r,D)
    plot Z(0) u 4:($6/$7) w lp ls 1 t 'Atomic ramp', Z(1) u 4:($6/$7) w lp ls 3 t 'Cell staircase', 1 w l dt 3 lc rgb S notitle
    set title tb('Changing the field above onset'); set xlabel 'Channel length (cells)'; set ylabel 'Interband current / onset law'; set logscale x 2; set format x '%g'; set key bottom left
    P=sprintf('<awk ''$2>0'' %sonset_held.dat',D)
    plot P u 1:6 w lp ls 1 t 'Atomic ramp', '' u 1:7 w lp ls 3 t 'Held at threshold', 1 w l dt 3 lc rgb S notitle
}
if (n==17) {
    set title ta('Approach to threshold'); set xlabel 'Excess bias (mV)'; set ylabel 'Interband current / onset law'; set logscale x; set xrange [.009:150]; set yrange [.85:1.15]; set key bottom left
    O(N)=sprintf('<awk ''$1==%d && $3>0'' %sonset.dat',N,D)
    plot for [i=1:3] O(int(word('4 32 64',i))) u ($2*1000):($4/$8) w lp ls i t word('4 32 64',i).' cells'
    set title tb('Can the onset be seen?'); set ylabel 'Intraband / interband current'; set logscale y; set yrange [1e-8:1e6]; set ytics 1e2; set format y '10^{%T}'; set key bottom left
    plot 1 w l dt 3 lc rgb S notitle, for [i=1:2] O(int(word('4 32',i))) u ($2*1000):($5/$4) w l ls i t word('4 32',i).' cells'
}
if (n==18) {
    do for [g=0:1] {
        set title (g?tb('Gap = 1 eV'):ta('Pristine')); set xlabel 'Bias (V)'; set ylabel 'I_{matrix} − I_{exact} (nA)'
        if (g==0) { set key at screen .5,.055 center center vertical } else { unset key }
        do for [i=1:3] {
            Q = sprintf('<awk ''NR==FNR {if ($1!="#") e[$1+0]=$4; next} $1==%d && $2==%d && $3==%d {print $4,1000*($5-e[$4+0])}'' %siv_%s.dat %siv_matrix.dat',g,(i==2?4000:2000),(i==3?801:401),D,(g?'gapped':'pristine'),D)
            if (i==1) { q1=Q }; if (i==2) { q2=Q }; if (i==3) { q3=Q }
        }
        plot q1 w lp ls 1 t '2000 × 401', q2 w lp ls 2 t '4000 × 401', q3 w lp ls 3 t '2000 × 801'
    }
}
if (n==19) {
    set xrange [-1:1]; set xtics .5; set xlabel 'Energy (eV)'; unset key
    set object 1 rect from first -.32,graph 0 to first .32,graph 1 behind fc rgb '#e6edf4' fs solid noborder
    set title ta('Shared lead modes'); set ylabel 'Transmission'; set yrange [0:*]
    plot D.'window.dat' u 2:3 w l ls 1
    kt = 8.617333262e-5*300
    f(x) = 1./(1.+exp(x/kt))
    set title tb('Weight in the current integral'); set ylabel '10^{10} T (f_L − f_R)'
    plot D.'window.dat' u 2:($3*1e10*(f($2-.05)-f($2+.05))) w l lw 1.7 lc rgb R
}
unset multiplot
if (ARG2 eq 'qt') { pause mouse close }
