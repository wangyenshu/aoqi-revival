// REVIVAL: fl.containers.ScrollPane, the scroll pane of the Flash components. The 2014 game had
// the components in its library/uiskin (lost); the 2014 files that kept a copy of some of them
// (taken by tools/gen_core.py) have no ScrollPane, and the later modules still use it (the NPCs'
// talk panel, the message box, the house, the aquarium of 2014 …). This one is written from the
// component's documented interface on the 2014 BaseScrollPane: source (a class, a class name, a
// display object or a URL), content, scrollDrag, update/refreshPane, the scroll positions and
// policies of the base, the upSkin/disabledSkin styles.
package fl.containers
{
   import fl.core.InvalidationType;
   import fl.core.UIComponent;
   import fl.controls.ScrollPolicy;
   import fl.events.ScrollEvent;
   import fl.managers.IFocusManagerComponent;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.utils.getDefinitionByName;

   public class ScrollPane extends BaseScrollPane implements IFocusManagerComponent
   {
      private static var defaultStyles:Object = {
         "upSkin":"ScrollPane_upSkin",
         "disabledSkin":"ScrollPane_disabledSkin",
         "focusRectSkin":null,
         "focusRectPadding":null,
         "contentPadding":0
      };

      protected var _source:Object = "";
      protected var contentClip:Sprite;
      protected var currentContent:DisplayObject;
      protected var _scrollDrag:Boolean = false;
      protected var loader:Loader;
      private var dragX:Number = 0;
      private var dragY:Number = 0;
      private var dragH:Number = 0;
      private var dragV:Number = 0;

      public function ScrollPane()
      {
         super();
      }

      public static function getStyleDefinition() : Object
      {
         return UIComponent.mergeStyles(defaultStyles, BaseScrollPane.getStyleDefinition());
      }

      override protected function configUI() : void
      {
         super.configUI();
         this.contentClip = new Sprite();
         addChild(this.contentClip);
         this.contentClip.scrollRect = contentScrollRect;
         _horizontalScrollPolicy = ScrollPolicy.AUTO;
         _verticalScrollPolicy = ScrollPolicy.AUTO;
      }

      public function get source() : Object
      {
         return this._source;
      }

      public function set source(param1:Object) : void
      {
         this.clearContent();
         this._source = param1;
         if(param1 == null || param1 == "")
         {
            this.update();
            return;
         }
         var shown:DisplayObject = null;
         if(param1 is DisplayObject)
         {
            shown = param1 as DisplayObject;
         }
         else if(param1 is Class)
         {
            shown = new param1() as DisplayObject;
         }
         else
         {
            var cls:Object = null;
            try
            {
               cls = getDefinitionByName(String(param1));
            }
            catch(e:Error)
            {
            }
            if(cls != null)
            {
               shown = new cls() as DisplayObject;
            }
            else
            {
               this.load(new URLRequest(String(param1)));
               return;
            }
         }
         this.showContent(shown);
      }

      public function load(param1:URLRequest, param2:LoaderContext = null) : void
      {
         this.clearContent();
         this.loader = new Loader();
         this.loader.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoaded);
         this.loader.load(param1, param2 || new LoaderContext(false, ApplicationDomain.currentDomain));
         this.showContent(this.loader);
      }

      private function onLoaded(param1:Event) : void
      {
         this.update();
         dispatchEvent(new Event(Event.COMPLETE));
      }

      private function showContent(param1:DisplayObject) : void
      {
         this.currentContent = param1;
         if(param1 != null)
         {
            this.contentClip.addChild(param1);
         }
         this.update();
      }

      private function clearContent() : void
      {
         while(this.contentClip != null && this.contentClip.numChildren > 0)
         {
            this.contentClip.removeChildAt(0);
         }
         this.currentContent = null;
         if(this.loader != null)
         {
            this.loader.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onLoaded);
            this.loader = null;
         }
      }

      public function get content() : DisplayObject
      {
         return this.loader != null ? this.loader.content : this.currentContent;
      }

      public function get bytesLoaded() : Number
      {
         return this.loader != null ? this.loader.contentLoaderInfo.bytesLoaded : 0;
      }

      public function get bytesTotal() : Number
      {
         return this.loader != null ? this.loader.contentLoaderInfo.bytesTotal : 0;
      }

      public function get percentLoaded() : Number
      {
         return this.bytesTotal > 0 ? Math.round(this.bytesLoaded / this.bytesTotal * 100) : (this.currentContent != null ? 100 : 0);
      }

      public function update() : void
      {
         var c:DisplayObject = this.content;
         if(c == null)
         {
            setContentSize(0, 0);
         }
         else
         {
            setContentSize(Math.round(c.x + c.width), Math.round(c.y + c.height));
         }
         invalidate(InvalidationType.SIZE);
      }

      public function refreshPane() : void
      {
         this.update();
      }

      public function get scrollDrag() : Boolean
      {
         return this._scrollDrag;
      }

      public function set scrollDrag(param1:Boolean) : void
      {
         this._scrollDrag = param1;
         if(param1)
         {
            this.contentClip.addEventListener(MouseEvent.MOUSE_DOWN, this.startDragging);
         }
         else
         {
            this.contentClip.removeEventListener(MouseEvent.MOUSE_DOWN, this.startDragging);
         }
         this.contentClip.buttonMode = param1;
      }

      private function startDragging(param1:MouseEvent) : void
      {
         this.dragX = mouseX;
         this.dragY = mouseY;
         this.dragH = horizontalScrollPosition;
         this.dragV = verticalScrollPosition;
         if(stage != null)
         {
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.whileDragging);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.stopDragging);
         }
      }

      private function whileDragging(param1:MouseEvent) : void
      {
         horizontalScrollPosition = this.dragH - (mouseX - this.dragX);
         verticalScrollPosition = this.dragV - (mouseY - this.dragY);
      }

      private function stopDragging(param1:MouseEvent) : void
      {
         if(stage != null)
         {
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.whileDragging);
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.stopDragging);
         }
      }

      override protected function setVerticalScrollPosition(param1:Number, param2:Boolean = false) : void
      {
         var r:Rectangle = this.contentClip.scrollRect;
         if(r == null)
         {
            return;
         }
         r.y = param1;
         this.contentClip.scrollRect = r;
      }

      override protected function setHorizontalScrollPosition(param1:Number, param2:Boolean = false) : void
      {
         var r:Rectangle = this.contentClip.scrollRect;
         if(r == null)
         {
            return;
         }
         r.x = param1;
         this.contentClip.scrollRect = r;
      }

      override protected function drawLayout() : void
      {
         super.drawLayout();
         var r:Rectangle = this.contentClip.scrollRect || new Rectangle();
         r.width = availableWidth;
         r.height = availableHeight;
         this.contentClip.scrollRect = r;
         this.contentClip.x = this.contentClip.y = contentPadding;
         this.contentClip.cacheAsBitmap = useBitmapScrolling;
      }

      override protected function drawBackground() : void
      {
         var old:DisplayObject = background;
         background = getDisplayObjectInstance(getStyleValue(enabled ? "upSkin" : "disabledSkin"));
         if(background == null)
         {
            background = new Sprite();
         }
         background.width = width;
         background.height = height;
         addChildAt(background, 0);
         if(old != null && old != background && old.parent == this)
         {
            removeChild(old);
         }
      }

      override protected function handleScroll(param1:ScrollEvent) : void
      {
         super.handleScroll(param1);
      }
   }
}
