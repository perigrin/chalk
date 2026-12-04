my $out = ""; open(my $fh, ">>", \$out) or die; print $fh "x" for 1..3; close $fh; print length($out), "\n";
