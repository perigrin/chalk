sub k { $_[0] = 5 unless !@_ } my @a = (1, 2); k(@a); print "@a\n";
