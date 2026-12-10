my $f = sub { for my $w (@_) { $w =~ s/a/A/; print "$w " } }; my @a = ("ab", "cd"); $f->(@a); print "@a\n";
