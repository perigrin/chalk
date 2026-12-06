package P; sub w { caller() } package main; print scalar(P::w()), "\n";
