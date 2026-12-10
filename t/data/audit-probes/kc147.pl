sub mod { $_[0] .= '!'; 'r' } my $x = $ENV{CHALK_NO_SUCH} // 'v'; my $s = join ',', $x, mod($x), $x; print "$s\n";
