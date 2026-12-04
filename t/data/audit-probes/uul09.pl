my $out = ""; open(my $fh, ">", \$out) or die; print $fh "a", "b"; printf $fh "%03d", 5; print {$fh} "\n"; close $fh; print $out;
