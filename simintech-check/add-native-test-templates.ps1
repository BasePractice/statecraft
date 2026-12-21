$writerFile = Join-Path $cache 'AnimationSignals.xprt'
if (-not (Test-Path $writerFile)) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Визуализация и анимация/Индикаторы/Авиационные приборы и индикаторы/Задание значений сигналов.prt') $writerFile
}
$signalFile = Join-Path $cache 'SignalReadExample.xprt'
if (-not (Test-Path $signalFile)) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Приёмы работы/База данных (сигналов)/Чтение сигналов по списку имён/Чтение сигналов по списку имён.prt') $signalFile
}
$documents.Writer = [System.Xml.XmlDocument]::new()
$documents.Writer.Load($writerFile)
$classes.Writer = 'Запись в список сигналов'
$signalExample = [System.Xml.XmlDocument]::new()
$signalExample.Load($signalFile)
