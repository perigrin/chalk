my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $c = ($s =~ tr/l//); my $n = ((my $t = $s) =~ tr/a-z/A-Z/); print "$n $s $t\n";
