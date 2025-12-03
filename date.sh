#!/bin/bash
echo `date` $@ >> log.txt;
cat log.txt;