sub foo; print exists &foo ? "y" : "n", defined &foo ? "y" : "n", "\n";
