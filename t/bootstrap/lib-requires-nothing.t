#!/usr/bin/env perl
# ABOUTME: Guard: lib/ loads every module with `use`, at compile time; no `require`, at file
# ABOUTME: level or in a sub. Each one left is named.

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Find;

# WHY. A `require` runs while the program runs: its module's file-level code
# runs then, not before the main line, and B::SoN cannot put it on the wire
# ("a followed module's file-level code beyond plain `our` data (...:
# require)"). Chalk compiles its own lib, so lib says what it loads up front.
my @found;
find( { no_chdir => 1, wanted => sub {
    return unless /\.pm\z/;
    my $file = $File::Find::name;
    open my $fh, '<', $file or die "$file: $!";
    my $pod = 0;
    while ( my $line = <$fh> ) {
        $pod = 1 if $line =~ /\A=[a-z]/;
        $pod = 0, next if $line =~ /\A=cut/;
        next if $pod;
        last if $line =~ /\A__(?:END|DATA)__\b/;
        push @found, "$file:$. $1" if $line =~ /\A\s*require\s+([A-Za-z][\w:]*)/;
    }
} }, 'lib' );

is_deeply( [ sort @found ], [], 'lib/ requires no module (it uses them)' )
    or diag "required:\n" . join "\n", map { "  $_" } sort @found;

done_testing;
