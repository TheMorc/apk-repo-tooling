<?php
#load Packages.json
$json = file_get_contents(__DIR__ . '/armel/Packages.json');
if ($json === false) {
    die('Unable to read package database.');
}
$json_data = json_decode($json, true);

$packages = $json_data['packages'];

#whar, how even
if (json_last_error() !== JSON_ERROR_NONE) {
    die('Invalid JSON: ' . json_last_error_msg());
}

function h($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function format_size($size) {
    return $size >= 1048576 ? number_format($size / 1048576, 2) . ' MB' : number_format($size / 1024, 1) . ' KB';
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
</head>

<body>
	<div>
	    <input type="text" placeholder="Search packages..." onkeyup="filterPackages(this.value)" onchange="filterPackages(this.value)" >
	
	    <b>
	        <?= count($packages) ?> packages available
	    </b>
	
	    <table id="packages">
	        <tbody>
	        <?php foreach ($packages as $package): ?>
	            <tr>
	                <td>
	                    <a href="<?= h(isset($package['url']) ? $package['url'] : '') ?>"><?= h($package['name']) ?></a>
	                    <br>
	                    <?= h($package['description']) ?>
	                </td>

	                <td><?= h($package['version']) ?></td>
	                <td>
	                	<?= h(isset($package['license']) ? $package['license'] : '') ?>
	                	<br>
	                	<?= h(isset($package['maintainer']) ? $package['maintainer'] : '') ?>
	                </td>
	                <td><?= format_size($package['installed-size']) ?></td>
	            </tr>
	        <?php endforeach; ?>
	        </tbody>
	    </table>
	</div>
	
	<script type="text/javascript">
	function filterPackages(search) {
	    var rows = document.getElementById('packages').getElementsByTagName('tbody')[0].getElementsByTagName('tr');
	    search = search.toLowerCase();

	    for (var i = 0; i < rows.length; i++) {
	        var row = rows[i];
	        var text = row.innerText || row.textContent || row.innerHTML;

	        row.style.display = text.toLowerCase().indexOf(search) >= 0 ? '' : 'none';
	    }
	}
	</script>
</body>
</html>
