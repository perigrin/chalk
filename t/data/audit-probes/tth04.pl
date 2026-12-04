my $s = "a cat, concat; cat."; my @m = $s =~ /\bcat\b/g; my @n = $s =~ /\Bcat/g; my $c = () = $s =~ /\b\w/g; print scalar(@m), scalar(@n), $c, "\n";
