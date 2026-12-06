our $g = 1; sub t { local $g = 2; return $g } my $v = t(); print "$v$g\n";
