my $s = "the cat sat"; my $n = () = $s =~ /\w+/g; my @w = $s =~ /(\w)\w*/g; my ($f, $l) = $s =~ /^(\w+).*?(\w+)$/; print "$n@w $f$l\n";
