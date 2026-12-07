my $s = $ENV{CHALK_NO_SUCH} // "hello world"; my $c = ($s =~ tr/o//); (my $t = $s) =~ tr/a-z/A-Z/; print "$c $t\n";
