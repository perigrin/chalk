sub f { wantarray ? "l" : "s" } my @a = (f()) x 2; my $c = () = f(); print "@a$c\n"; print "y\n" if f() eq "s";
