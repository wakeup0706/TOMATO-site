## Movable Type Configuration File
##
## This file defines system-wide
## settings for Movable Type. In 
## total, there are over a hundred 
## options, but only those 
## critical for everyone are listed 
## below.
##
## Information on all others can be 
## found at:
##  http://www.movabletype.jp/documentation/config

#======== REQUIRED SETTINGS ==========

CGIPath        /mt/
StaticWebPath  /mt/mt-static/
StaticFilePath /home/ia29/public_html/mt/mt-static

#======== DATABASE SETTINGS ==========

ObjectDriver DBI::mysql
Database ia29
DBUser ia29
DBPassword qy2UmoTq
DBHost localhost

#======== MAIL =======================
EmailAddressMain coder@lykaon.co.jp
MailTransfer sendmail
SendMailPath /usr/lib/sendmail
    
DefaultLanguage ja

ImageDriver ImageMagick


UserSessionTimeout 43200

UserLockoutLimit 999
IPLockoutLimit 999

NewsboxURL disable

#======== PHP =======================
HTMLPerms 0777
HTMLUmask 0022
DirUmask 0022
DBUmask 0022
