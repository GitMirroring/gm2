#!/usr/bin/python
#
# gnucoding.py a utility for wrapping clang and formatting parameters.
#
# Copyright (C) 2007-2018 Free Software Foundation, Inc.
# Contributed by Gaius Mulley <gaius@glam.ac.uk>.
#
# This file is part of GNU Modula-2.
#
# GNU Modula-2 is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3, or (at your option)
# any later version.
#
# GNU Modula-2 is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
# General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with GNU Modula-2; see the file COPYING.  If not, write to the
# Free Software Foundation, 51 Franklin Street, Fifth Floor, Boston, MA
# 02110-1301, USA.  */
#

import os, sys, getopt

convertComments, verbose, debugging = False, False, False
inputName, outputName = '-', '-'

maxWidth = 70
debugging = False

clangCommand = 'clang-format -style="{BasedOnStyle: gnu, SortIncludes: false}" '


#
#  usage - output very brief usage instructions.
#

def usage (code = 0):
    print "gnucoding [-o outputfile] [-c] [-v] inputfile.c"
    print "  -o outputfile   (this must be before the final inputfile on the command line)"
    print "  -c              reformat comments."
    print "  -v              verbose."
    os.sys.exit (code)

#
#  collectArgs - configure the global variables from the command line arguments.
#

def collectArgs ():
    global verbose, debugging, convertComments
    outputName = "-"
    try:
        optlist, l = getopt.getopt(sys.argv[1:],':cdho:v')
    except getopt.GetoptError:
        usage (1)
    for opt in optlist:
        if opt[0] == '-c':
            convertComments = True
        if opt[0] == '-h':
            usage ()
        if opt[0] == '-o':
            outputName = opt[1]
        if opt[0] == '-v':
            verbose = True
        if opt[0] == '-d':
            debugging = True
    if len (l) > 0:
        return l[0], outputName
    return "-", outputName


def openFiles (inputName):
    if inputName == '-':
        inputFile = sys.stdin
    else:
        try:
            inputFile = open (inputName)
        except:
            print "unable to open input file", inputName
            usage (2)
    return inputFile


def getTemp (n):
    if n == 0:
        return "/tmp/t"
    else:
        return "/tmp/t1"


def safeSystem (command):
    if verbose:
        print command
    os.system (command)

def genGPL (inputName):
    return """
/* """ + inputName + """ --fixme-- tiny description required.

   Copyright (C) 2018 Free Software Foundation, Inc.
   Contributed by Gaius Mulley <gaius.mulley@southwales.ac.uk>

This file is part of GNU Modula-2.

GNU Modula-2 is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 3, or (at your option)
any later version.

GNU Modula-2 is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
General Public License for more details.

You should have received a copy of the GNU General Public License
along with GCC; see the file COPYING3.  If not see
<http://www.gnu.org/licenses/>.  */
"""


#
# addbuffer - adds a word to the comment buffer ensuring it complied to the GNU coding standard.
#

def addbuffer (buf, words):
    words = words.lstrip ()
    if buf.rfind ("\n") >= 0:
        linelength = len (buf) - buf.rfind ("\n")
    else:
        linelength = len (buf)

    if linelength + len (words) > maxWidth:
        buf += "\n"
    elif (len (buf) > 0) and (buf[-1] == "."):
        buf += "  "
    elif linelength > 1:
        buf += " "
    return buf + words


#
#  isMultiLine - returns True if there is more than a single line of comment.
#

def isMultiLine (comment):
    return len (comment.splitlines ()) > 1


#
#  formatText -
#

def formatText (text, indent):
    words = text.split ()
    formatted = ""
    length = 0
    for w in words:
        if w != "":
            if length + 1 + len (w) > maxWidth:
                length = indent
                formatted += "\n"
                formatted += " " * indent
            formatted += w
            length += len (w)
            if w[-1] in [".", "?"]:
                formatted += " "
                length += 1
            formatted += " "
            length += 1
    return formatted


def add (line, words):
    if line == "":
        return words
    elif line[-1] == " ":
        return line + words
    else:
        return line + " " + words


#
#  reformatMultiLine - reformats a multiline comment.  It detects a function header
#                      comment and also comments with '*' down a leading column.
#

def reformatMultiLine (comment):
    if debugging:
        print "multiline", comment
    comment = comment.lstrip ()
    comment = comment.lstrip ("\n")
    formatted = ""
    para = ""
    indent = 0
    if debugging:
        print "while", comment
    for l in comment.splitlines ():
        line = l.lstrip ()
        if debugging:
            print "line", line
        if (len (line) > 0) and (line[0] == "*"):
            line = line[1:]
            indent = len (l) - len (line) + 1
        line = line.lstrip ()
        line = line.rstrip ()
        if line == "":
            # blank line
            if (formatted != "") and (para != ""):
                formatted += "\n\n"
            formatted += formatText (para, indent)
            para = ""
        else:
            para = add (para, line)
    if para != "":
        formatted += "\n\n"
        formatted += formatText (para, indent)
    return formatted


#
#  reformatSingleLine - reformats a single line comment.  It checks to see that
#                       a full stop is placed at the end and adds two spaces.
#

def reformatSingleLine (comment):
    comment = comment.rstrip ()
    if len (comment) > 0:
        if comment[-1] in [".", "?", ":", ";"]:
            comment += "  "
        else:
            comment += ".  "
    return comment


#
#  reformatComment - convert comment text to GNU standards.
#

def reformatComment (comment):
    if isMultiLine (comment):
        return reformatMultiLine (comment)
    return reformatSingleLine (comment)


def safeCut (text, low, high):
    return text[:low], text[high:]


#
#  commentsToGNU - convert comments into GNU conforming comments.
#

def commentsToGNU (sourceText):
    formattedCode = ""
    seenCode = False
    codeLimit = 0
    openCom = sourceText.find ("/*", codeLimit)
    closeCom = sourceText.find ("*/", openCom)
    while (openCom >= 0) and (closeCom >= 0):
        commentText = sourceText[openCom:closeCom]
        if debugging:
            print "raw comment =", commentText
        commentText = reformatComment (commentText)
        if debugging:
            print "formatted comment =", commentText
        preCode, postCode = safeCut (sourceText, openCom, closeCom)
        if debugging:
            print "preCode =", preCode, "postCode =", postCode, "commentText =", commentText
        sourceText = preCode + commentText
        codeLimit = len (sourceText)
        sourceText += postCode
        # print "the sourceText is now"
        # print sourceText
        openCom = sourceText.find ("/*", codeLimit)
        closeCom = sourceText.find ("*/", openCom)
    return sourceText


#
#  convertToGNU
#

def convertToGNU (inputFile, inputName, outputName):
    text = inputFile.read ()
    if convertComments:
        text = commentsToGNU (text)
    open (getTemp (0), "w").write (text)
    if outputName == "-":
        safeSystem (clangCommand + getTemp (0))
    elif inputName == outputName:
        safeSystem (clangCommand + getTemp (0) + " > " + getTemp (1))
        safeSystem ("mv " + getTemp (1) + " " + outputName)
        safeSystem ("rm " + getTemp (0))
    else:
        safeSystem (clangCommand + getTemp (0) + " > " + outputName)


#
#  main - start the program.
#

def main ():
    global inputName, outputName
    inputName, outputName = collectArgs ()
    inputFile = openFiles (inputName)
    convertToGNU (inputFile, inputName, outputName)


main ()
