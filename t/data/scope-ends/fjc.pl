use v5.42; no warnings;
my $P = "/tmp/t2-scope-fhz"; { open(my $w, ">", $P); print $w "zz"; }
my $k; { open(my $o, "<", $P) or die; $k = $o; } { open(my $o, "<", $P) or die; print scalar <$o>; } print "[", scalar(<$k>), "]\n";
