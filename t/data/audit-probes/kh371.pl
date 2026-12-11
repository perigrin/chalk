our $g = "aa"; open my $o, '>', \$g or die; print $o "zz"; close $o; print "[$g]"; $g =~ s/z/y/; print "[$g]\n";
