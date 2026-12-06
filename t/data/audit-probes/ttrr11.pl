my $text = "the cat and the hat and the bat"; my %c; $c{$_}++ for split " ", $text; print join(" ", map { "$_:$c{$_}" } sort { $c{$b} <=> $c{$a} || $a cmp $b } keys %c), "\n";
