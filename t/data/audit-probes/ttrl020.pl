{ local $/ = "ab"; my $s = "xabab"; my $n = chomp $s; print "$s $n\n" }
