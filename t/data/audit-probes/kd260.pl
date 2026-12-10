sub f { return $_[0] } my $v = 'a'; $_ .= 'z' for f($v); print "$v\n";
