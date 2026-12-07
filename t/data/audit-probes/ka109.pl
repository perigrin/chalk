my $s = "a\nb\n"; open my $fh, '<', \$s; my $all = do { local $/; <$fh> }; print length($all), "\n";
