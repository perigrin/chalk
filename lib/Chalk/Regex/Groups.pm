# ABOUTME: Chalk::Regex::Groups: how many groups a pattern has, and which of them take part in every match of it.
# ABOUTME: Read from its text alone, so of a pattern that no matcher of Chalk's takes too.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Regex::Groups {
    # of_pattern($pattern, $flags) -> [ is it in every match? for each group ], or undef where the text does not say: an
    # empty pattern is the last one that matched; a verb ends the match early; `(?|`, a recursion, a condition and code
    # number the groups, or run them, in another way; /n makes none; and an x or n in the middle changes how it is read.
    # A match may pass a group over that is in one arm of a `|`, that may be there no times, or that looks ahead or behind.
    sub of_pattern ( $pattern, $flags ) {
        return undef if $pattern eq '' || $flags =~ /n/;
        return undef if $pattern =~ /\(\*|\(\?(?:[|R0-9(?{&\[]|[-+][0-9]|P[>=]|\^?[a-z]*-?[a-z]*[xn])/;
        my $x = $flags =~ /x/ ? true : false;
        my @sure;
        # a group that is open: how many were before it, is it a group itself, has it a `|`, does it look
        my @open = ( { before => 0, own => 0, arms => false, looks => false } );
        my $i = 0;
        while ( $i < length $pattern ) {
            my $c = substr( $pattern, $i, 1 );
            if ( $c eq '\\' ) { $i += substr( $pattern, $i + 1, 1 ) eq 'c' ? 3 : 2 }
            elsif ( $c eq '[' ) {
                $i = _after_class( $pattern, $i );
                return undef if !$i;
            }
            elsif ( $x && $c eq '#' ) { $i = _after( $pattern, "\n", $i ) }
            elsif ( $c eq '(' ) {
                my $next = substr( $pattern, $i + 1, 3 );
                if ( $next =~ /\A\?#/ ) { $i = _after( $pattern, ')', $i ); next }
                my $looks = $next =~ /\A\?<?[=!]/ ? true : false;
                my $own   = !$looks && $next =~ /\A(?:[^?]|\z|\?P?<|\?')/ ? 1 : 0;
                push @open, { before => scalar(@sure), own => $own, arms => false, looks => $looks };
                push @sure, true if $own;
                $i++;
            }
            elsif ( $c eq ')' ) {
                my $of = pop @open;
                return undef if !@open;
                $i++;
                my $from = $of->{looks} || _may_be_none( substr( $pattern, $i ), $x ) ? $of->{before} : $of->{arms} ? $of->{before} + $of->{own} : scalar(@sure);
                for my $k ( $from .. $#sure ) { $sure[$k] = false }
            }
            else {
                $open[-1]{arms} = true if $c eq '|';
                $i++;
            }
        }
        return undef if @open != 1;
        if ( $open[0]{arms} ) { $_ = false for @sure }
        return \@sure;
    }

    # _after($text, $end, $from) -> the place after the next $end, or the end of the text.
    sub _after ( $text, $end, $from ) {
        my $at = index( $text, $end, $from );
        return $at < 0 ? length $text : $at + 1;
    }
    # _after_class($pattern, $i) -> the place after the `[...]` that starts there, or 0 if it has no end.
    sub _after_class ( $pattern, $i ) {
        $i++;
        $i++ if substr( $pattern, $i, 1 ) eq '^';
        # (a bracket that comes first is one of its characters)
        $i++ if substr( $pattern, $i, 1 ) eq ']';
        while ( $i < length $pattern ) {
            my $rest = substr( $pattern, $i );
            return $i + 1 if $rest =~ /\A\]/;
            if    ( $rest =~ /\A\\/ )                 { $i += 2 }
            elsif ( $rest =~ /\A(\[:\^?[a-z]+:\])/ ) { $i += length $1 }
            else                                       { $i++ }
        }
        return 0;
    }
    # _may_be_none($rest, $x) -> does what comes after a group let it be there no times?
    sub _may_be_none ( $rest, $x ) {
        while ( $rest =~ /\A\(\?#/ || $x && $rest =~ /\A[\s#]/ ) {
            my $gone = $rest =~ /\A\(/ ? _after( $rest, ')', 0 ) : $rest =~ /\A#/ ? _after( $rest, "\n", 0 ) : 1;
            $rest = substr( $rest, $gone );
        }
        return $rest =~ /\A(?:[?*]|\{\s*(?:0+\s*(?:,\s*[0-9]*\s*)?|,\s*[0-9]+\s*)\})/ ? true : false;
    }
}
