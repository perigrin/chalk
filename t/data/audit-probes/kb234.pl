my $s = $ENV{CHALK_NO_SUCH} // 'hello'; my $r = \$s; substr(my $t = $s, 0, 1, 'J'); print "$s $t\n";
