# ABOUTME: a closure with a signature, called through a code value with another count of arguments,
# ABOUTME: dies as perl's does -- perl's words, at the call's line, for an eval to catch.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my $c = sub ($p, $q) { $p + $q }; my %h = (a => $c); print eval { $h{a}->(1) } // "died: $@", "\n";},
      'too few' ],
    [ q{use v5.36; my %h = (a => sub ($p) { "p$p" }); print eval { $h{a}->(1, 2, 3) } // "died: $@", "\n";},
      'too many' ],
    [ q{use v5.36; my %h = (a => sub ($p, @r) { "p$p@r" }); print eval { $h{a}->() } // "died: $@", "\n"; print $h{a}->(1, 2), "\n";},
      'a slurpy parameter: at least' ],
    [ q{use v5.36; my %h = (a => sub ($p, $q = 7) { "$p$q" }); print eval { $h{a}->(1, 2, 3) } // "died: $@", "\n"; print eval { $h{a}->() } // "died: $@", "\n"; print $h{a}->(1), "\n";},
      'a default: at most, at least' ],
    [ q{use v5.36; my %h = (a => sub ($p) { "p$p" }); my @l = (1, 2);
sub f ($c, @x) {
    return $c->(@x);
}
print eval { f($h{a}, @l) } // "died: $@", "\n"; print f($h{a}, 4), "\n";},
      'a list\'s count, at the line of the call' ],
    [ q{package Foo { use v5.36; sub mk ($k) { return sub ($y) { $y + $k } } } use v5.36; my $c = Foo::mk(1); print eval { $c->() } // "died: $@", "\n"; print $c->(2), "\n";},
      'a closure of another package\'s sub: named by it' ],
    [ q{use v5.36; my %h = (a => sub ($p) { "p$p" }); sub g ($c) { my $r = $c->(1, 2); return "not here $r" } print "before\n"; print g($h{a}); print "after\n";},
      'not caught: the program ends, perl\'s words on stderr' ],
    [ q{use v5.36; sub two ($p, $q) { $p + $q } my %h = (a => \&two); print eval { $h{a}->(1) } // "died: $@", "\n"; print $h{a}->(1, 2), "\n";},
      'a named sub\'s code value' ],
);
for my $case (@same) {
    my ($src, $name) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

# WHICH PACKAGE a closure of the file's own code is in is not on the wire where
# the file changes package: stopped by name, never another package's name.
my $r = tap(q{use v5.36; package Bar; my %h = (a => sub ($p) { $p }); package main; print eval { $h{a}->() } // "died: $@", "\n";} . "\n");
isnt $r->{verdict}, 'SAME', 'a file-level closure of an unknown package is not lowered whole';
like $r->{llvm}{err} // '', qr/refused at run time: a call of a signature of another arity/, '... stopped by name' or diag explain $r;

done_testing;
