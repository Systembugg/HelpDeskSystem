<html>

<head>

<style>

body{font-family:Arial;padding:40px;}

input{padding:10px;}

button{padding:10px;}

</style>

</head>

<body>

<h2>Add Category</h2>

<form action="<%=request.getContextPath()%>/CategoryServlet" method="post">

<input name="name" placeholder="Category Name">

<button>Add</button>

</form>

</body>

</html>