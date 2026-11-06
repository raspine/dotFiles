cmake_minimum_required(VERSION 3.16)
project(sample CXX)

function(say_hello)
  message(STATUS "hello")
endfunction()

add_executable(sample sample.cpp)
