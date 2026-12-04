my $data = "abc"; open(my $fh, "<", \$data) or die; local $/; my $all = <$fh>; print length($all), "\n"; my $c = do { open(my $g, "<", \$data); getc($g) }; print "$c\n";
