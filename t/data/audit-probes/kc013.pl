my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; sub up { $_[0] = uc $_[0] } up(my $t = $s); print "$s $t\n";
