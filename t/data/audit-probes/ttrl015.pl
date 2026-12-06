sub j { local $" = "/"; "@_" } print j(1, 2), " @{[3, 4]}\n";
