extends Control

# menu and miscellaneous sounds
func BackgroundNoise() -> void :
	$BackgroundNoise.play()

func mCloseSound() -> void :
	$MenuClose.play()

func mOpenSound() -> void :
	$MenuOpen.play()

func clickSound() -> void : 
	$Click.play()

func switchingtoolsSound() -> void :
	$Switchingtool.play()

# plant and tilling related sounds
func plopSound() -> void :
	$Ploptile.play()

func plantgrownSound() -> void :
	$Plantgrown.play()

func harvestSound() -> void :
	$Harvest.play()

func plantwaterSound() -> void :
	$Plantwater.play()

# store related sounds
func storeopenSound() -> void :
	$StoreOpen.play()

func storecloseSound() -> void :
	$StoreClose.play()
