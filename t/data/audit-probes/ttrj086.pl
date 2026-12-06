sub k { $_[$#_] = 5 if $#_ >= 0 } my @a = (1, 2); k(@a); print "@a\n";
