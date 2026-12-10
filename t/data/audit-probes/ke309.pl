my $x = 'ab'; sub g { $_[0] .= 'z'; 'g' } my $s = join ',', $x, g($x), $x; print "$s\n";
