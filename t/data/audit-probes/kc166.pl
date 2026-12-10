my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; sub app { ${ $_[0] } .= '!' } my $t; app(\($t = $s)); print "$s $t\n";
