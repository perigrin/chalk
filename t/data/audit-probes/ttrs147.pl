sub three { 3 } sub r { my $x = do { (1, three()) }; $x } print r(), "\n";
