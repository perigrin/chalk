my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $c = ($s =~ tr/a//); (our $T = $s) =~ tr/a-z/A-Z/; print "$s $T\n";
