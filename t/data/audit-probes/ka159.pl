my $s = $ENV{CHALK_NO_SUCH} // "hello"; $s =~ tr/l/L/; (my $t = $s) =~ tr/a-z/A-Z/; print "$s $t\n";
