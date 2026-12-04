my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { (@x, c()) } my @l = r(); print "@l\n";
