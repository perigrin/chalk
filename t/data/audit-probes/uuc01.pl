sub foo { 1 } print exists &foo ? "y" : "n", exists &bar ? "y" : "n", defined &foo ? "y" : "n", defined &bar ? "y" : "n", "\n";
