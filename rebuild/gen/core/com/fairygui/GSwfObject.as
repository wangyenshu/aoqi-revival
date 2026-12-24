// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class GSwfObject extends GObject
   {
      
      protected var _container:Sprite;
      
      protected var _content:DisplayObject;
      
      protected var _playing:Boolean;
      
      protected var _frame:int;
      
      public function GSwfObject()
      {
         super();
         this._playing = true;
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new Sprite());
         this._container = param1 as Sprite;
      }
      
      final public function get movieClip() : MovieClip
      {
         return MovieClip(this._content);
      }
      
      final public function get playing() : Boolean
      {
         return this._playing;
      }
      
      public function set playing(param1:Boolean) : void
      {
         if(this._playing != param1)
         {
            this._playing = param1;
            if(Boolean(this._content) && this._content is MovieClip)
            {
               if(this._playing)
               {
                  MovieClip(this._content).gotoAndPlay(this._frame + 1);
               }
               else
               {
                  MovieClip(this._content).gotoAndStop(this._frame + 1);
               }
            }
            updateGear(5);
         }
      }
      
      final public function get frame() : int
      {
         return this._frame;
      }
      
      public function set frame(param1:int) : void
      {
         if(this._frame != param1)
         {
            this._frame = param1;
            if(Boolean(this._content) && this._content is MovieClip)
            {
               if(this._playing)
               {
                  MovieClip(this._content).gotoAndPlay(this._frame + 1);
               }
               else
               {
                  MovieClip(this._content).gotoAndStop(this._frame + 1);
               }
            }
            updateGear(5);
         }
      }
      
      override public function dispose() : void
      {
         packageItem.owner.removeItemCallback(packageItem,this.__swfLoaded);
         super.dispose();
      }
      
      override public function constructFromResource() : void
      {
         sourceWidth = packageItem.width;
         sourceHeight = packageItem.height;
         initWidth = sourceWidth;
         initHeight = sourceHeight;
         setSize(sourceWidth,sourceHeight);
         packageItem.owner.addItemCallback(packageItem,this.__swfLoaded);
      }
      
      private function __swfLoaded(param1:Object) : void
      {
         var content:Object = param1;
         if(Boolean(this._content))
         {
            this._container.removeChild(this._content);
         }
         this._content = DisplayObject(content);
         if(Boolean(this._content))
         {
            try
            {
               this._container.addChild(this._content);
            }
            catch(e:Error)
            {
               _content = null;
            }
         }
         if(Boolean(this._content) && this._content is MovieClip)
         {
            if(this._playing)
            {
               MovieClip(this._content).gotoAndPlay(this._frame + 1);
            }
            else
            {
               MovieClip(this._content).gotoAndStop(this._frame + 1);
            }
         }
      }
      
      override protected function handleSizeChanged() : void
      {
         this.handleScaleChanged();
      }
      
      override protected function handleScaleChanged() : void
      {
         _displayObject.scaleX = _width / sourceWidth * _scaleX;
         _displayObject.scaleY = _height / sourceHeight * _scaleY;
      }
      
      override public function getProp(param1:int) : *
      {
         switch(param1)
         {
            case ObjectPropID.Playing:
               return this.playing;
            case ObjectPropID.Frame:
               return this.frame;
            default:
               return super.getProp(param1);
         }
      }
      
      override public function setProp(param1:int, param2:*) : void
      {
         switch(param1)
         {
            case ObjectPropID.Playing:
               this.playing = param2;
               break;
            case ObjectPropID.Frame:
               this.frame = param2;
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         super.setup_beforeAdd(param1,param2);
         var _loc3_:String = param1.@playing;
         this._playing = _loc3_ != "false";
      }
   }
}

