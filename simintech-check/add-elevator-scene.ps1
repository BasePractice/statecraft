$graphicsFile = Join-Path $cache 'AnimationSignals.xprt'
if (-not (Test-Path $graphicsFile)) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Визуализация и анимация/Индикаторы/Авиационные приборы и индикаторы/Задание значений сигналов.prt') $graphicsFile
}
$signalsFile = Join-Path $cache 'SignalReadExample.xprt'
if (-not (Test-Path $signalsFile)) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Приёмы работы/База данных (сигналов)/Чтение сигналов по списку имён/Чтение сигналов по списку имён.prt') $signalsFile
}
$graphics = [System.Xml.XmlDocument]::new()
$graphics.Load($graphicsFile)
$signalExample = [System.Xml.XmlDocument]::new()
$signalExample.Load($signalsFile)
$documents.Writer = $graphics
$classes.Writer = 'Запись в список сигналов'
$signalNames = @('LiftCabin','LiftDoor','LiftM1','LiftM2','LiftK0','LiftK1','LiftK2','LiftK3','LiftK4','LiftKD0','LiftKD1')
$signalList = $page.SelectSingleNode('signal_list')
foreach ($i in 0..($signalNames.Count - 1)) {
    $signalName = $signalNames[$i]
    $signal = $document.ImportNode($signalExample.SelectSingleNode('//page/signal_list/data'), $true)
    Set-Field $signal 'name' (Plain $signalName)
    Set-Field $signal 'caption' (Plain $signalName)
    Set-Field $signal 'value' (Plain 0)
    Set-Field $signal 'textvalue' (Plain 0)
    [void]$signalList.AppendChild($signal)
    Add-Block Writer ('Write' + $signalName) 1536 (-80 + 48 * $i)
    Set-Property $blocks[('Write' + $signalName)].Node 'custom_props' 'signals' (Plain $signalName)
    Connect Elevator $i ('Write' + $signalName) 0
}

function Add-SceneShape($class, $name, $points, $color) {
    $source = $graphics.SelectSingleNode('//page/object[class_name="' + (Plain $class) + '"]')
    if ($null -eq $source) { throw "Нет примитива $class" }
    $shape = $document.ImportNode($source, $true)
    Set-Field $shape 'name' (Plain $name)
    Set-Field $shape 'color' (Plain $color)
    Set-Field $shape 'points/value' (Plain $points)
    Set-Property $shape 'visual_props' 'Name' (Plain $name)
    Set-Property $shape 'visual_props' 'Points' (Plain $points)
    Set-Property $shape 'visual_props' 'Color' (Plain $color)
    [void]$page.AppendChild($shape)
    return $shape
}
function Add-SceneRect($name, $x, $y, $width, $height, $color) {
    $points = "[(${x} , ${y}),($($x + $width) , ${y}),(${x} , $($y + $height))]"
    [void](Add-SceneShape FillRect $name $points $color)
}
function Add-SceneLabel($name, $text, $x, $y) {
    $shape = Add-SceneShape TextLabel $name "[(${x} , ${y})]" 0
    Set-Property $shape 'visual_props' 'Text' (Plain $text)
}

Add-SceneLabel SceneTitle 'Шахта лифта' 1800 -128
Add-SceneRect Shaft 1800 -88 128 440 14738398
for ($floor = 0; $floor -lt 5; $floor++) {
    $y = 320 - 88 * $floor
    Add-SceneRect ('FloorLine' + $floor) 1800 $y 128 2 8421504
    Add-SceneLabel ('FloorText' + $floor) ("Этаж $floor") 1744 ($y - 24)
    Add-SceneRect ('FloorLamp' + $floor) 1944 ($y - 28) 12 12 8421504
}
Add-SceneRect CabinShape 1816 264 96 56 6256448
Add-SceneRect DoorLeft 1824 272 40 44 11184810
Add-SceneRect DoorRight 1864 272 40 44 11184810
Add-SceneLabel MotorLabel 'М1 / М2' 1800 384
Add-SceneLabel DoorLabel 'КД0 / КД1' 1800 424
Add-SceneRect Motor1 1896 376 12 12 8421504
Add-SceneRect Motor2 1912 376 12 12 8421504
Add-SceneRect DoorClosed 1896 416 12 12 8421504
Add-SceneRect DoorOpened 1912 416 12 12 8421504

$sceneScript = @'
initialization
  var cabinpos, doorpos, m1, m2, kd0, kd1, floor0, floor1, floor2, floor3, floor4:double;
end;
if paintstep then begin
  eval("cabinpos=LiftCabin");
  eval("doorpos=LiftDoor");
  eval("m1=LiftM1");
  eval("m2=LiftM2");
  eval("kd0=LiftKD0");
  eval("kd1=LiftKD1");
  eval("floor0=LiftK0");
  eval("floor1=LiftK1");
  eval("floor2=LiftK2");
  eval("floor3=LiftK3");
  eval("floor4=LiftK4");
  move((0,-cabinpos*0.088),CabinShape);
  move((-doorpos*0.4,-cabinpos*0.088),DoorLeft);
  move((doorpos*0.4,-cabinpos*0.088),DoorRight);
  if m1 <> 0 then Motor1.Color = 65280 else Motor1.Color = 8421504;
  if m2 <> 0 then Motor2.Color = 65280 else Motor2.Color = 8421504;
  if kd0 <> 0 then DoorClosed.Color = 65280 else DoorClosed.Color = 8421504;
  if kd1 <> 0 then DoorOpened.Color = 65280 else DoorOpened.Color = 8421504;
@LAMPS@
end;
'@
$lamps = ''
for ($i = 0; $i -lt 5; $i++) {
    $lamps += "  if floor$i <> 0 then FloorLamp$i.Color = 65280 else FloorLamp$i.Color = 8421504;`n"
}
$sceneScript = $sceneScript.Replace('@LAMPS@', $lamps)
$encoded = $sceneScript.Replace("`r", '').Replace("`n", ($tick + '#13#10' + $tick)).Replace('<', ($tick + '#60' + $tick)).Replace('>', ($tick + '#62' + $tick))
Set-Field $page 'script' (Plain $encoded)
Save-Scheme '11-knuth-elevator' 'scene'
