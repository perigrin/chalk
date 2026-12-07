my $s = $ENV{CHALK_NO_SUCH} // "a b c"; (my $t = $s) =~ s/(\w)/uc $1/ge; my $n = ($s =~ s/ /_/g); print "$t $s $n\n";
