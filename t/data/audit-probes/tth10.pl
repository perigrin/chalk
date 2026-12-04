my $s = "x=1;y=22;z=333"; my %h = $s =~ /(\w)=(\d+)/g; print join(",", map { "$_$h{$_}" } sort keys %h), "\n";
