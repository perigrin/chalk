my $f = "/tmp/_trp_$$.g"; open(my $i, "<", $f) or print "no: ", ($! =~ /No such file/ ? "ENOENT" : "other"), "\n";
