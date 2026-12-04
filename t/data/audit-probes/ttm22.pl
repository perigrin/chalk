while (my $l = <DATA>) { chomp $l; next unless $l =~ /\S/; my ($n, @v) = split /,/, $l; my $t = 0; $t += $_ for @v; print "$n=$t;" } print "\n";
__DATA__
a,1,2

b,3,4,5
