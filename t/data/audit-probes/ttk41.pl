my $x = 10; sub rdx { $x } sub wrx { $x = shift } sub incx { $x++ } wrx(5); incx(); incx(); my $a = rdx(); { my $x = 99; wrx(7); $a .= rdx() . $x; } print "$a$x\n";
