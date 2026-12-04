my $s = "x=1,y=2"; my $n = (my @m = $s =~ /(\w)=(\d)/g); print "$n\n";
