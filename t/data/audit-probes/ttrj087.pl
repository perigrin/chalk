sub k { my $n = @_; $_[0] = $n if $n } my @a = (1, 2); k(@a); print "@a\n";
