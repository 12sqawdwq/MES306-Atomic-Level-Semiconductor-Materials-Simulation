# From Project/:  for n in 1 2 3 4 5 6 7; do gnuplot -c tools/study.gp $n; done
#                 gnuplot -c tools/study.gp N qt    opens figure N in a Gnuplot window
# Blue is pristine and red is gapped (1 eV) wherever materials are compared.
if (ARGC < 1 || int(ARG1) < 1 || int(ARG1) > 7) exit error 'Choose figure 1 to 7'
n = int(ARG1)
set encoding utf8
set minussign
if (ARG2 eq 'qt') {
    set terminal qt size 1440,620 enhanced font 'Nimbus Sans,14' title sprintf('MES306TC   |   Figure %d', n)
} else {
    set terminal pdfcairo size 17cm,(n==1 ? 5.0 : 7.2)*1cm enhanced font 'Nimbus Sans,9' fontscale 0.93 lw 1.1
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
if (n > 1) { set multiplot layout 1,2 margins 0.10,0.985,0.185,0.915 spacing 0.125,0 }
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
    set title ta('KG at neutrality') offset 0,-0.6
    set logscale xy; set xrange [8:150]; set yrange [4e-4:3e4]; set format y '10^{%T}'
    set xlabel 'Broadening η (meV)'; set ylabel 'σ_{KG}(0)  (e^{2}/h)' offset 0.6; set key left top Left reverse
    set xtics (10,20,50,100)
    plot D.'kg_neutrality.dat' u ($2*1e3):($1==0?$3:NaN) w p pt 7 ps 0.8 lc rgb B t 'Pristine', 4/pi w l lc rgb B dt 2 t '4/π', \
         '' u ($2*1e3):($1==1?$3:NaN) w p pt 5 ps 0.8 lc rgb R t 'Gapped, Δ = 1 eV', 4/pi/(1+(500./x)**2) w l lc rgb R dt 2 t '(4/π) / [1 + (m/η)^{2}]'
    set title tb('NEGF, gapped uniform device') offset 0,-0.6
    unset logscale; set logscale y; set xrange [0:1.2]; set yrange [1e-15:10]; set ytics 1e-15,1e3,1; set xtics 0.2; set key inside right bottom noreverse Right
    set xlabel 'Fermi energy (eV)'; set ylabel 'Transmission per period' offset 0.6
    plot D.'trans_gapped.dat' u 1:($5>0?$5:NaN) w l lw 5 lc rgb '#e9b9b3' t 'Open modes, η = 0', '' u 1:2 w l lw 1.6 lc rgb C3 t 'η = 25 meV', \
         '' u 1:3 w l dt 4 lw 1.6 lc rgb C1 t '1 meV', '' u 1:4 w l dt 2 lw 1.6 lc rgb C2 t '1 μeV'
}
if (n == 4) {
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
if (n == 5) {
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
if (n == 6) {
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
if (n == 7) {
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
    set arrow 1 from 1, graph 0 to 1, graph 1 nohead dt 3 lw 1.2 lc rgb S
    set label 1 'eV = Δ' at 1.05,1e-7 left tc rgb K font ',8.5'
    plot P u 1:4 w l lw 1.8 lc rgb B notitle, Q u 1:($1>0.02?$5:NaN) w l dt 2 lw 1.6 lc rgb R notitle, F u 1:($1>0.02?$2:NaN) w l lw 1.8 lc rgb R notitle, \
         D.'iv_gapped_25meV.dat' u 1:3 w p pt 6 ps 0.7 lc rgb R t 'Fixed, η = 25 meV', '' u 1:2 w p pt 5 ps 0.6 lc rgb R t 'Ramp, η = 25 meV'
}
unset multiplot
if (ARG2 eq 'qt') { pause mouse close }
