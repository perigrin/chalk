my $s = "a,b;c d"; my @p = split /[,; ]/, $s; my $j = join "+", @p; (my $t = $s) =~ s/[,;]/ /g; my @q = split ' ', $t; print "$j ", scalar(@q), "\n";
