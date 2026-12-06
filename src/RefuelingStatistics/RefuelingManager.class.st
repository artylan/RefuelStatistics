"
Ein Objekt dieser Klasse liest und wertet aus alle Tankvorgänge einer CSV-Datei.
"
Class {
	#name : 'RefuelingManager',
	#superclass : 'Object',
	#instVars : [
		'refuelings'
	],
	#category : 'RefuelingStatistics',
	#package : 'RefuelingStatistics'
}

{ #category : 'initialization' }
RefuelingManager class >> readCsv [

	| manager |
	manager := self new readCsv.
	^ manager

]

{ #category : 'visualization' }
RefuelingManager >> createYearsChart [
	| series years euros chart plot |
	series := self yearsEurosSeries reversed.
	years := series collect: [ :each | each first ].
	euros := series collect: [ :each | each second ].

	plot := RSHorizontalBarPlot new x: euros y: years.
	plot
		barSize: 15;
		barOffset: -1.

	chart := RSCompositeChart new.
	chart add: plot.
	chart build.

	plot bars @ RSPopup.
	^ chart canvas
]

{ #category : 'initialization' }
RefuelingManager >> dump [

	refuelings do: [:each | Transcript show: each printString; cr ]
]

{ #category : 'accessing' }
RefuelingManager >> eurosPer100Kms [
	^ (self totalEuros - refuelings first euros) / self totalKms * 100
]

{ #category : 'accessing' }
RefuelingManager >> eurosPerLiter [
	^ self totalEuros / self totalLiters 
]

{ #category : 'utils' }
RefuelingManager >> format: str fill: fill [

	| len |
	len := fill size - str size.
	^ (fill copyFrom: 1 to: len) , str
]

{ #category : 'accessing' }
RefuelingManager >> literPer100Kms [
	^ (self totalLiters - refuelings first liters) / self totalKms * 100
]

{ #category : 'initialization' }
RefuelingManager >> readCsv [

	| lines |
	lines := (FileSystem workingDirectory / 'Opel Adam - OF-AW 150.txt') readStream contents lines.
	refuelings := lines collect: [ :line | RefuelingData fromCsvLine: line ]

]

{ #category : 'accessing' }
RefuelingManager >> sumEurosPerYear: aYear [
	^ (refuelings select: [ :each | each date year = aYear ])
		sum: [ :each | each euros ]
]

{ #category : 'accessing' }
RefuelingManager >> totalEuros [
	^ refuelings sum: [ :each | each euros ]
]

{ #category : 'accessing' }
RefuelingManager >> totalKms [
	^ refuelings last km - refuelings first km
]

{ #category : 'accessing' }
RefuelingManager >> totalLiters [
	^ refuelings sum: [ :each | each liters ]
]

{ #category : 'accessing' }
RefuelingManager >> years [
	^ (refuelings collect: [ :each | each date year ]) asSet sorted
]

{ #category : 'accessing' }
RefuelingManager >> yearsEurosSeries [
	^ self years collect: [ :year |
		{ year. ((self sumEurosPerYear: year) roundTo: 1/100) asFloat } ]
]
