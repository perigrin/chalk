my $s = $ENV{CHALK_NO_SUCH} // 'hello'; my $c = ($s =~ tr/l//); substr(my $t = $s, 1, 1) = 'E'; print "$s $t\n";
