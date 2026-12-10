my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; sub app { ${ $_[0] } .= '!' } app(\(my $t = $s)); print "$s $t\n";
