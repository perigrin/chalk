my $s = "one two three"; my $c = 0; $c++ while $s =~ /\w+/g; my @len = map { length } $s =~ /\w+/g; (my $r = $s) =~ s/(\w+)/length($1)/ge; print "$c @len $r\n";
