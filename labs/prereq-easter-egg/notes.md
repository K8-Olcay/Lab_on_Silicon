# Prerequisite Challenge Note — Easter Egg

## Purpose

The Easter Egg challenge was completed as a prerequisite for the A02 Nested Easter Egg challenge. Completing the first challenge was necessary because it revealed the encoded value required to continue to the nested challenge.

## Method

Reconnaissance began at the Juice Shop `/ftp/` directory, where the `eastere.gg` file was identified. Direct access to the file was restricted because the application only allowed `.md` and `.pdf` files.

The file was retrieved by appending a poison null byte and an allowed file extension to the request:

`curl -s 'http://127.0.0.1:3000/ftp/eastere.gg%2500.md'`

The response confirmed that the Easter Egg had been found and revealed a Base64-encoded string. This encoded value became the starting point for the Nested Easter Egg challenge.

## Result

The Easter Egg challenge was successfully completed. The Base64 value recovered from `eastere.gg` was carried forward into the A02 Nested Easter Egg challenge, where it was decoded and investigated further.