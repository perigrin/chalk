my $fh = \*STDOUT; print $fh "ref\n"; printf $fh "%s\n", "fmt"; print {$fh} "blk\n";
