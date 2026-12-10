our @Y = ('ab'); sub g { $Y[0] .= 'z'; return 1 } my $s = join ',', $Y[0], g(), $Y[0]; print "$s\n";
