JAVAC       = javac
SRC         = Ccwc.java
CLASS       = Ccwc.class
SCRIPT      = ccwc
INSTALL_DIR = /usr/local/bin

.PHONY: build install clean

build: $(CLASS)
	@chmod +x $(SCRIPT)

$(CLASS): $(SRC)
	$(JAVAC) $(SRC)

install: build
	cp $(CLASS) $(INSTALL_DIR)/$(CLASS)
	cp $(SCRIPT) $(INSTALL_DIR)/$(SCRIPT)
	chmod +x $(INSTALL_DIR)/$(SCRIPT)

clean:
	rm -f $(CLASS)
