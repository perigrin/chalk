open(my $o, ">", \my $buf) or die; print $o "x"; printf $o "%d", 5; close $o; print "$buf\n";
