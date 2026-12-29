# From Project/:  gnuplot -c tools/study.gp N        writes figures/study/figN.pdf
#                 gnuplot -c tools/study.gp N qt     opens the same figure in a Gnuplot window
if (ARGC < 1 || int(ARG1) < 1 || int(ARG1) > 5) exit error 'Choose figure 1 to 5'
n = int(ARG1)
set encoding utf8
if (ARG2 eq 'qt') {
    set terminal qt size 1440,620 enhanced font 'Nimbus Sans,14' title sprintf('MES306TC   |   Figure %d', n)
} else {
    set terminal pdfcairo size 17cm,6.6cm enhanced font 'Nimbus Sans,9' lw 1.1
    set output sprintf('figures/study/fig%d.pdf', n)
}
D = 'data/study/'
B = '#174576'; R = '#ad3328'; G = '#00806c'; O = '#c98500'; K = '#30363d'; S = '#8a939c'
set border lw 1 lc rgb K
set tics in scale 0.7,0.35 textcolor rgb K
set key samplen 2 spacing 1.15 font ',8'
set multiplot layout 1,2 margins 0.085,0.985,0.16,0.92 spacing 0.10,0
ta(s) = '{/:Bold a}   '.s
tb(s) = '{/:Bold b}   '.s
hv = sqrt(3)/2*2.46*2.7

if (n == 1) {
    set title ta('Conductivity follows the chosen broadening') offset 0,-0.6
    set xlabel 'Energy (eV)'; set ylabel 'η σ_{KG} / E   (e^{2}/h)' offset 1
    set xrange [0:3.2]; set yrange [0:1.6]; set key top left
    f(c,e) = D.'kg_'.c.'_'.e.'meV.dat'
    plot f('pristine','50') u 1:($1>0?0.05*$2/$1:NaN) w l lw 2 lc rgb B t 'Pristine, η = 50 meV', \
         f('pristine','12.5') u 1:($1>0?0.0125*$2/$1:NaN) w p pt 6 ps 0.35 lc rgb B t 'Pristine, 12.5 meV', \
         f('gapped','50') u 1:($1>0?0.05*$2/$1:NaN) w l lw 2 lc rgb R t 'Gapped, η = 50 meV', \
         f('gapped','12.5') u 1:($1>0?0.0125*$2/$1:NaN) w p pt 4 ps 0.35 lc rgb R t 'Gapped, 12.5 meV', \
         (x>0.5 ? 1-0.25/x**2 : NaN) w l dt 2 lc rgb K t 'Dirac, η → 0'
    set title tb('At neutrality') offset 0,-0.6
    set logscale xy; set xrange [8:150]; set yrange [4e-4:4]; set format y '10^{%T}'
    set xlabel 'Broadening η (meV)'; set ylabel 'σ_{KG}(0)   (e^{2}/h)' offset 0.3; set key at graph 0.97,0.72
    set xtics (10,20,50,100)
    plot 4/pi w l lc rgb B dt 2 t '4/π', 4/pi/(1+(500./x)**2) w l lc rgb R dt 2 t '(4/π) / [1 + (Δ/2η)^{2}]', \
         D.'kg_neutrality.dat' u ($2*1e3):($1==0?$3:NaN) w p pt 7 ps 0.8 lc rgb B t 'Pristine', \
         '' u ($2*1e3):($1==1?$3:NaN) w p pt 5 ps 0.8 lc rgb R t 'Gapped, Δ = 1 eV'
}
if (n == 2) {
    set xlabel 'Energy (eV)'; set ylabel 'Transmission per repeat' offset 1
    set title ta('Pristine') offset 0,-0.6
    set xrange [0:3]; set yrange [0:1.05]; set key top left
    plot D.'trans_pristine.dat' u 1:5 w l lw 5 lc rgb '#c5d3e3' t 'Exact mode count', '' u 1:4 w l lw 1.3 lc rgb B t 'η = 1 μeV', \
         '' u 1:3 w l dt 4 lw 1.6 lc rgb G t '1 meV', '' u 1:2 w l dt 2 lw 1.6 lc rgb R t '25 meV'
    set title tb('Gapped, Δ = 1 eV') offset 0,-0.6
    set xrange [0:1.2]; set logscale y; set yrange [1e-15:3]; set format y '10^{%T}'; set key bottom right
    set ytics 1e3
    plot D.'trans_gapped.dat' u 1:($5>0?$5:NaN) w l lw 5 lc rgb '#c5d3e3' t 'Exact mode count', '' u 1:4 w l lw 1.3 lc rgb B t 'η = 1 μeV', \
         '' u 1:3 w l dt 4 lw 1.6 lc rgb G t '1 meV', '' u 1:2 w l dt 2 lw 1.6 lc rgb R t '25 meV'
}
if (n == 3) {
    set title ta('Pristine sheet between doped contacts') offset 0,-0.6
    set logscale x 2; set xrange [1.4:66]; set yrange [0:1.5]; set key at graph 0.97,0.62
    set xlabel 'Channel length L (nm)'; set ylabel 'GL/W (e^{2}/h)   or   Fano factor' offset 1
    c(s,j) = sprintf('<awk ''$1==0 && $2==%s {print $4/10, $%d}'' %scontacts.dat', s, j, D)
    plot 4/pi w l dt 2 lc rgb K t '4/π', 1./3 w l dt 3 lc rgb K t '1/3', \
         c('-0.5',6) w lp pt 7 ps 0.7 lc rgb B t 'GL/W, contact shift −0.5 eV', c('-1',6) w lp pt 5 ps 0.7 lc rgb R t '−1.0 eV', \
         c('-1.5',6) w lp pt 9 ps 0.8 lc rgb G t '−1.5 eV', c('-1',7) w lp pt 4 ps 0.7 lc rgb R t 'Fano, −1.0 eV'
    set title tb('One curve for every gap and length') offset 0,-0.6
    unset logscale x; set logscale y; set xrange [0:26]; set yrange [1e-22:10]; set format y '10^{%T}'; set ytics 1e4
    set xlabel 'mL/ħv'; set ylabel 'GL/W (e^{2}/h)' offset 1; set key top right
    s = sprintf('<sort -g -k5 %scontacts.dat', D)
    g(d) = sprintf('<awk ''$1==%s'' %scontacts.dat', d, D)
    set xtics 5
    plot s u 5:($1>0?$8:NaN) w l lw 1.5 lc rgb K t 'Dirac theory, no fit', g('0.1') u 5:6 w p pt 6 ps 0.8 lc rgb B t 'Δ = 0.1 eV', \
         g('0.2') u 5:6 w p pt 4 ps 0.8 lc rgb G t '0.2 eV', g('0.4') u 5:6 w p pt 8 ps 0.9 lc rgb O t '0.4 eV', \
         g('1') u 5:6 w p pt 7 ps 0.7 lc rgb R t '1.0 eV'
}
if (n == 4) {
    set title ta('Gapped device under bias') offset 0,-0.6
    set xlabel 'Energy (eV)'; set ylabel 'Transmission per repeat' offset 1
    set logscale y; set xrange [-2:2]; set yrange [1e-7:1]; set format y '10^{%T}'; set key at graph 0.5,0.98 center top
    set xtics 1
    plot D.'spectra_gapped.dat' u 1:3 w l lw 1.6 lc rgb B t '0.5 V', '' u 1:4 w l lw 1.6 dt 5 lc rgb G t '1.0 V', \
         '' u 1:5 w l lw 1.6 dt 2 lc rgb R t '1.5 V', '' u 1:6 w l lw 1.6 dt 4 lc rgb O t '2.0 V'
    set title tb('Midgap transmission against Landau–Zener') offset 0,-0.6
    set xlabel 'π(Δ/2)^{2} / ħvF'; set ylabel 'T(0,V) / [(W/π)(F/ħv)^{1/2}]' offset 1
    set xrange [0:16]; set yrange [1e-7:20]; set key top right; set xtics 4; set ytics 10
    z(N,j) = sprintf('<awk ''$2==0 && $3==%d {f=$5; print 3.14159265*($1/2)^2/(%.8f*f), $%d/(2.46/3.14159265*sqrt(f/%.8f))}'' %szener.dat', N, hv, j, hv, D)
    plot exp(-x) w l lw 1.5 lc rgb K t 'exp(−x), no fit', z(4,6) w p pt 7 ps 0.6 lc rgb B t '4 cells, +V', \
         z(8,6) w p pt 5 ps 0.6 lc rgb G t '8', z(16,6) w p pt 9 ps 0.7 lc rgb O t '16', z(32,6) w p pt 13 ps 0.8 lc rgb R t '32', \
         z(32,7) w p pt 12 ps 0.8 lc rgb R t '32, −V'
}
if (n == 5) {
    set xlabel 'Bias (V)'; set ylabel 'Current per repeat (μA)' offset 1
    set title ta('Coherent limit') offset 0,-0.6
    set xrange [0:2]; set yrange [0:22]; set key top left
    plot D.'iv_pristine.dat' u 1:3 w l dt 2 lw 1.6 lc rgb B t 'Pristine, fixed', '' u 1:2 w l lw 1.8 lc rgb B t 'Pristine, ramp', \
         D.'iv_gapped.dat' u 1:3 w l dt 2 lw 1.6 lc rgb R t 'Gapped, fixed', '' u 1:2 w l lw 1.8 lc rgb R t 'Gapped, ramp'
    set title tb('Gapped device: what broadening adds') offset 0,-0.6
    set logscale y; set yrange [1e-11:100]; set format y '10^{%T}'; set key bottom right; set ytics 100
    set arrow 1 from 1, graph 0 to 1, graph 1 nohead dt 3 lc rgb S
    set label 1 'eV = Δ' at 1.04, 1e-5 tc rgb S font ',8'
    plot D.'iv_gapped.dat' u 1:3 w l dt 2 lw 1.6 lc rgb R t 'Fixed, η = 1 μeV', '' u 1:4 every 2 w p pt 6 ps 0.5 lc rgb K t 'Fixed, exact modes', \
         '' u 1:2 w l lw 1.8 lc rgb R t 'Ramp, η = 1 μeV', \
         'data/m2/gap1.0_selected_bias_iv.dat' u 1:3 w p pt 4 ps 0.6 lc rgb B t 'Fixed, η = 25 meV', '' u 1:2 w p pt 5 ps 0.6 lc rgb B t 'Ramp, η = 25 meV'
}
unset multiplot
if (ARG2 eq 'qt') { pause mouse close }
