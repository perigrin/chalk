sub k { $_[0]++ if @_ > 1 } my @a = (1, 2); k(@a); print "@a\n";
