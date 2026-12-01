@echo off
setlocal
cd /d "%~dp0"

set "TOMCAT_HOME=C:\apache-tomcat-8.0.49"
set "OUT=src\main\webapp\WEB-INF\classes"
if exist "%OUT%" rmdir /s /q "%OUT%"
mkdir "%OUT%"

javac -encoding UTF-8 -cp "%TOMCAT_HOME%\lib\servlet-api.jar" -d "%OUT%" ^
  src\main\java\com\minecake\ai\*.java ^
  src\main\java\com\minecake\controller\*.java ^
  src\main\java\com\minecake\controller\admin\*.java ^
  src\main\java\com\minecake\dao\*.java ^
  src\main\java\com\minecake\dto\*.java ^
  src\main\java\com\minecake\filter\*.java ^
  src\main\java\com\minecake\util\*.java

xcopy /Y /E "src\main\webapp\*" "%TOMCAT_HOME%\webapps\cake-webproject\"
echo 완료되었습니다!
pause