my $data = "x\ny\n"; open(my $fh, "<", \$data) or die; my $n = () = <$fh>; print "$n\n"; seek($fh, 0, 0); my $l = <$fh>; print tell($fh), $l;
