my $s = "x"; $s =~ s/x/\$1/; my $t = "y"; $t =~ s/y/a\/b/; my $u = "z"; $u =~ s{z}{a/b}; my $v = "w"; $v =~ s#w#"q"#e; my $w = "tab"; $w =~ s/a/\t/; print "$s $t $u $v ", length($w), "\n";
