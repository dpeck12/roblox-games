-- Server entry point. Runs once when a server starts.
local CourseBuilder = require(script.CourseBuilder)
local Progress = require(script.Progress)

CourseBuilder.buildIfMissing()
Progress.start()
