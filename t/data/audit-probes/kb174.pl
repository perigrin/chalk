my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $c = ($s =~ tr/a//); my $u = uc(my $t = $s); print "$s $t $u\n";
