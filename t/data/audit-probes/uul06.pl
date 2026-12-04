my $data = "l1\nl2\nl3\n"; open(my $fh, "<", \$data) or die; my @l = <$fh>; close $fh; chomp @l; print scalar(@l), "@l\n";
