my @a = (3, 1, 2); my $s = ""; $s .= $_ for sort { $a <=> $b } @a; $s .= $_ * 2 foreach reverse @a; print "$s\n" if @a; print "no\n" unless @a;
