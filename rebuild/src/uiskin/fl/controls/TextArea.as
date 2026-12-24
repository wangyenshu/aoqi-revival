// REVIVAL: fl.controls.TextArea, the text area of the Flash components (see fl.containers.ScrollPane
// for why it is written here). A text field with a vertical and a horizontal UIScrollBar that
// follow it (UIScrollBar.scrollTarget), on the TextArea_upSkin/TextArea_disabledSkin background,
// with the members of the documented interface: text, htmlText, editable, wordWrap,
// condenseWhite, the scroll positions and policies, selection, restrict, maxChars,
// displayAsPassword, textWidth/textHeight, appendText, setSelection; the styles textFormat,
// disabledTextFormat, textPadding, embedFonts.
package fl.controls
{
   import fl.core.InvalidationType;
   import fl.core.UIComponent;
   import fl.events.ComponentEvent;
   import fl.managers.IFocusManagerComponent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.TextEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.ui.Keyboard;

   public class TextArea extends UIComponent implements IFocusManagerComponent
   {
      private static var defaultStyles:Object = {
         "upSkin":"TextArea_upSkin",
         "disabledSkin":"TextArea_disabledSkin",
         "focusRectSkin":null,
         "focusRectPadding":null,
         "textFormat":null,
         "disabledTextFormat":null,
         "textPadding":3,
         "embedFonts":false
      };

      protected static const SCROLL_BAR_STYLES:Object = {
         "downArrowDisabledSkin":"downArrowDisabledSkin",
         "downArrowDownSkin":"downArrowDownSkin",
         "downArrowOverSkin":"downArrowOverSkin",
         "downArrowUpSkin":"downArrowUpSkin",
         "upArrowDisabledSkin":"upArrowDisabledSkin",
         "upArrowDownSkin":"upArrowDownSkin",
         "upArrowOverSkin":"upArrowOverSkin",
         "upArrowUpSkin":"upArrowUpSkin",
         "thumbDisabledSkin":"thumbDisabledSkin",
         "thumbDownSkin":"thumbDownSkin",
         "thumbOverSkin":"thumbOverSkin",
         "thumbUpSkin":"thumbUpSkin",
         "thumbIcon":"thumbIcon",
         "trackDisabledSkin":"trackDisabledSkin",
         "trackDownSkin":"trackDownSkin",
         "trackOverSkin":"trackOverSkin",
         "trackUpSkin":"trackUpSkin",
         "repeatDelay":"repeatDelay",
         "repeatInterval":"repeatInterval"
      };

      public var textField:TextField;
      protected var _verticalScrollBar:UIScrollBar;
      protected var _horizontalScrollBar:UIScrollBar;
      protected var background:DisplayObject;
      protected var _editable:Boolean = true;
      protected var _wordWrap:Boolean = true;
      protected var _html:Boolean = false;
      protected var _savedHTML:String = "";
      protected var _horizontalScrollPolicy:String = ScrollPolicy.AUTO;
      protected var _verticalScrollPolicy:String = ScrollPolicy.AUTO;

      public function TextArea()
      {
         super();
      }

      public static function getStyleDefinition() : Object
      {
         return UIComponent.mergeStyles(defaultStyles, ScrollBar.getStyleDefinition());
      }

      override protected function configUI() : void
      {
         super.configUI();
         tabChildren = true;
         this.textField = new TextField();
         addChild(this.textField);
         this.textField.type = TextFieldType.INPUT;
         this.textField.multiline = true;
         this.textField.wordWrap = true;
         this.textField.addEventListener(Event.CHANGE, this.onChange);
         this.textField.addEventListener(TextEvent.TEXT_INPUT, this.onTextInput);
         this.textField.addEventListener(Event.SCROLL, this.onTextScroll);
         this.textField.addEventListener(KeyboardEvent.KEY_DOWN, this.onKeyDown);
         this._verticalScrollBar = new UIScrollBar();
         this._verticalScrollBar.name = "V";
         this._verticalScrollBar.visible = false;
         this._verticalScrollBar.focusEnabled = false;
         copyStylesToChild(this._verticalScrollBar, SCROLL_BAR_STYLES);
         addChild(this._verticalScrollBar);
         this._horizontalScrollBar = new UIScrollBar();
         this._horizontalScrollBar.name = "H";
         this._horizontalScrollBar.visible = false;
         this._horizontalScrollBar.focusEnabled = false;
         this._horizontalScrollBar.direction = ScrollBarDirection.HORIZONTAL;
         copyStylesToChild(this._horizontalScrollBar, SCROLL_BAR_STYLES);
         addChild(this._horizontalScrollBar);
         this._verticalScrollBar.scrollTarget = this.textField;
         this._horizontalScrollBar.scrollTarget = this.textField;
      }

      private function onChange(param1:Event) : void
      {
         param1.stopPropagation();
         dispatchEvent(new Event(Event.CHANGE, true));
         invalidate(InvalidationType.DATA);
      }

      private function onTextInput(param1:TextEvent) : void
      {
         param1.stopPropagation();
         dispatchEvent(new TextEvent(TextEvent.TEXT_INPUT, true, false, param1.text));
      }

      private function onTextScroll(param1:Event) : void
      {
         invalidate(InvalidationType.SCROLL);
      }

      private function onKeyDown(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == Keyboard.ENTER)
         {
            dispatchEvent(new ComponentEvent(ComponentEvent.ENTER, true));
         }
      }

      public function get text() : String
      {
         return this.textField.text;
      }

      public function set text(param1:String) : void
      {
         this.textField.text = param1 == null ? "" : param1;
         this._html = false;
         invalidate(InvalidationType.DATA);
         invalidate(InvalidationType.STYLES);
      }

      public function get htmlText() : String
      {
         return this.textField.htmlText;
      }

      public function set htmlText(param1:String) : void
      {
         this._html = true;
         this._savedHTML = param1 == null ? "" : param1;
         this.textField.htmlText = this._savedHTML;
         invalidate(InvalidationType.DATA);
         invalidate(InvalidationType.STYLES);
      }

      public function appendText(param1:String) : void
      {
         this.textField.appendText(param1);
         invalidate(InvalidationType.DATA);
      }

      public function get condenseWhite() : Boolean
      {
         return this.textField.condenseWhite;
      }

      public function set condenseWhite(param1:Boolean) : void
      {
         this.textField.condenseWhite = param1;
         invalidate(InvalidationType.DATA);
      }

      public function get editable() : Boolean
      {
         return this._editable;
      }

      public function set editable(param1:Boolean) : void
      {
         this._editable = param1;
         invalidate(InvalidationType.STATE);
      }

      public function get wordWrap() : Boolean
      {
         return this._wordWrap;
      }

      public function set wordWrap(param1:Boolean) : void
      {
         this._wordWrap = param1;
         invalidate(InvalidationType.STATE);
      }

      public function get horizontalScrollPolicy() : String
      {
         return this._horizontalScrollPolicy;
      }

      public function set horizontalScrollPolicy(param1:String) : void
      {
         this._horizontalScrollPolicy = param1;
         invalidate(InvalidationType.SIZE);
      }

      public function get verticalScrollPolicy() : String
      {
         return this._verticalScrollPolicy;
      }

      public function set verticalScrollPolicy(param1:String) : void
      {
         this._verticalScrollPolicy = param1;
         invalidate(InvalidationType.SIZE);
      }

      public function get horizontalScrollPosition() : Number
      {
         return this.textField.scrollH;
      }

      public function set horizontalScrollPosition(param1:Number) : void
      {
         drawNow();
         this.textField.scrollH = param1;
      }

      public function get verticalScrollPosition() : Number
      {
         return this.textField.scrollV;
      }

      public function set verticalScrollPosition(param1:Number) : void
      {
         drawNow();
         this.textField.scrollV = param1;
      }

      public function get maxHorizontalScrollPosition() : int
      {
         return this.textField.maxScrollH;
      }

      public function get maxVerticalScrollPosition() : int
      {
         return this.textField.maxScrollV;
      }

      public function get horizontalScrollBar() : UIScrollBar
      {
         return this._horizontalScrollBar;
      }

      public function get verticalScrollBar() : UIScrollBar
      {
         return this._verticalScrollBar;
      }

      public function get textWidth() : Number
      {
         drawNow();
         return this.textField.textWidth;
      }

      public function get textHeight() : Number
      {
         drawNow();
         return this.textField.textHeight;
      }

      public function get length() : Number
      {
         return this.textField.text.length;
      }

      public function get restrict() : String
      {
         return this.textField.restrict;
      }

      public function set restrict(param1:String) : void
      {
         this.textField.restrict = param1;
      }

      public function get maxChars() : int
      {
         return this.textField.maxChars;
      }

      public function set maxChars(param1:int) : void
      {
         this.textField.maxChars = param1;
      }

      public function get displayAsPassword() : Boolean
      {
         return this.textField.displayAsPassword;
      }

      public function set displayAsPassword(param1:Boolean) : void
      {
         this.textField.displayAsPassword = param1;
      }

      public function get selectable() : Boolean
      {
         return this.textField.selectable;
      }

      public function set selectable(param1:Boolean) : void
      {
         this.textField.selectable = param1;
      }

      public function get alwaysShowSelection() : Boolean
      {
         return this.textField.alwaysShowSelection;
      }

      public function set alwaysShowSelection(param1:Boolean) : void
      {
         this.textField.alwaysShowSelection = param1;
      }

      public function get selectionBeginIndex() : int
      {
         return this.textField.selectionBeginIndex;
      }

      public function get selectionEndIndex() : int
      {
         return this.textField.selectionEndIndex;
      }

      public function setSelection(param1:int, param2:int) : void
      {
         this.textField.setSelection(param1, param2);
      }

      public function get imeMode() : String
      {
         return _imeMode;
      }

      public function set imeMode(param1:String) : void
      {
         _imeMode = param1;
      }

      override public function set enabled(param1:Boolean) : void
      {
         super.enabled = param1;
         mouseChildren = enabled;
         invalidate(InvalidationType.STATE);
      }

      override protected function draw() : void
      {
         if(isInvalid(InvalidationType.STATE))
         {
            this.textField.type = enabled && this._editable ? TextFieldType.INPUT : TextFieldType.DYNAMIC;
            this.textField.selectable = enabled;
            this.textField.wordWrap = this._wordWrap;
         }
         if(isInvalid(InvalidationType.STYLES, InvalidationType.STATE))
         {
            this.drawBackground();
            this.drawTextFormat();
            copyStylesToChild(this._verticalScrollBar, SCROLL_BAR_STYLES);
            copyStylesToChild(this._horizontalScrollBar, SCROLL_BAR_STYLES);
         }
         this.drawLayout();
         super.draw();
      }

      protected function drawBackground() : void
      {
         var old:DisplayObject = this.background;
         this.background = getDisplayObjectInstance(getStyleValue(enabled ? "upSkin" : "disabledSkin"));
         if(this.background == null)
         {
            this.background = new Sprite();
         }
         addChildAt(this.background, 0);
         if(old != null && old != this.background && old.parent == this)
         {
            removeChild(old);
         }
      }

      protected function drawTextFormat() : void
      {
         var fmt:Object = getStyleValue(enabled ? "textFormat" : "disabledTextFormat");
         if(fmt is TextFormat)
         {
            this.textField.setTextFormat(fmt as TextFormat);
            this.textField.defaultTextFormat = fmt as TextFormat;
         }
         this.textField.embedFonts = Boolean(getStyleValue("embedFonts"));
         if(this._html)
         {
            this.textField.htmlText = this._savedHTML;
         }
      }

      protected function drawLayout() : void
      {
         var pad:Number = Number(getStyleValue("textPadding")) || 0;
         var w:Number = width;
         var h:Number = height;
         this.textField.x = this.textField.y = pad;
         this.background.width = w;
         this.background.height = h;
         this.textField.width = Math.max(0, w - 2 * pad);
         this.textField.height = Math.max(0, h - 2 * pad);
         var vOn:Boolean = this._verticalScrollPolicy == ScrollPolicy.ON || this._verticalScrollPolicy == ScrollPolicy.AUTO && this.textField.maxScrollV > 1;
         var hOn:Boolean = !this._wordWrap && (this._horizontalScrollPolicy == ScrollPolicy.ON || this._horizontalScrollPolicy == ScrollPolicy.AUTO && this.textField.maxScrollH > 0);
         this.textField.width = Math.max(0, w - 2 * pad - (vOn ? ScrollBar.WIDTH : 0));
         this.textField.height = Math.max(0, h - 2 * pad - (hOn ? ScrollBar.WIDTH : 0));
         this._verticalScrollBar.visible = vOn;
         this._horizontalScrollBar.visible = hOn;
         if(vOn)
         {
            this._verticalScrollBar.x = w - ScrollBar.WIDTH;
            this._verticalScrollBar.y = 0;
            this._verticalScrollBar.height = h - (hOn ? ScrollBar.WIDTH : 0);
            this._verticalScrollBar.update();
            this._verticalScrollBar.drawNow();
         }
         if(hOn)
         {
            this._horizontalScrollBar.x = 0;
            this._horizontalScrollBar.y = h - ScrollBar.WIDTH;
            this._horizontalScrollBar.width = w - (vOn ? ScrollBar.WIDTH : 0);
            this._horizontalScrollBar.update();
            this._horizontalScrollBar.drawNow();
         }
      }
   }
}
