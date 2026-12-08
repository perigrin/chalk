my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $c = ($s =~ tr/a//); my $t = $s; $t =~ tr/a-z/A-Z/; print "$s $t\n";
