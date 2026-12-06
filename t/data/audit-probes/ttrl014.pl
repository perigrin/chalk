sub j { "@_" } { local $" = "/"; print j(1, 2), "\n" } print j(3, 4), "\n";
