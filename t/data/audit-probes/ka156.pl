my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $c = ($s =~ tr/l//); (my $t = $s) =~ tr/a-z/A-Z/; print "$s $t\n";
