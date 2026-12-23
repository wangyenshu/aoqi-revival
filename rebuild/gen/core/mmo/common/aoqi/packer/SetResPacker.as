// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.aoqi.packer
{
   import com.adobe.utils.StringUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.clearTimeout;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.DisplayUtil;
   import mmo.common.NumberUtil;
   import mmo.common.aoqi.packer.renderobj.SetObjGRender;
   import mmo.common.aoqi.packer.renderobj.SetObjRender;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;

   public class SetResPacker implements ISetResPacker
   {
      public function SetResPacker(param1:DisplayObject)
      {
         
      }
      public function get enabledThrowError() : Boolean
      {
         return false;
      }
      public function set enabledThrowError(param1:Boolean) : void
      {
         
      }
      public function get enabledSkipSelection() : Boolean
      {
         return false;
      }
      public function set enabledSkipSelection(param1:Boolean) : void
      {
         
      }
      public function set errorPreprocessor(param1:Function) : void
      {
         
      }
      public function set res(param1:*) : void
      {
         
      }
      public function setText(param1:*, param2:*) : ISetResPacker
      {
         return null;
      }
      public function setHtmlText(param1:*, param2:String) : ISetResPacker
      {
         return null;
      }
      public function setHyperLinkText(param1:*, param2:*, param3:String) : ISetResPacker
      {
         return null;
      }
      public function setVisible(param1:*, param2:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setVisibleIfDebug(param1:*) : ISetResPacker
      {
         return null;
      }
      public function setFrame(param1:*, param2:Object) : ISetResPacker
      {
         return null;
      }
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setSize(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         return null;
      }
      public function setPos(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         return null;
      }
      public function setScale(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         return null;
      }
      public function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setButtonMode(param1:*, param2:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setRotation(param1:*, param2:Number) : ISetResPacker
      {
         return null;
      }
      public function setAlpha(param1:*, param2:Number) : ISetResPacker
      {
         return null;
      }
      public function setProperties(param1:*, param2:*) : ISetResPacker
      {
         return null;
      }
      public function setAsBitmap(param1:*) : ISetResPacker
      {
         return null;
      }
      public function setTips(param1:*, param2:* = null) : ISetResPacker
      {
         return null;
      }
      public function setAnything(param1:*, param2:*, param3:Array = null) : ISetResPacker
      {
         return null;
      }
      public function setTheChild(param1:*, param2:*) : ISetResPacker
      {
         return null;
      }
      public function setByObj(param1:Object) : void
      {
         
      }
      public function setGTextVar(param1:*, param2:String, param3:String) : ISetResPacker
      {
         return null;
      }
      public function setGTextVarByObj(param1:*, param2:Object) : ISetResPacker
      {
         return null;
      }
      public function getChild(param1:*) : *
      {
         return null;
      }
      public function hasChild(param1:*) : Boolean
      {
         return false;
      }
      public function asGRes() : SetGResPacker
      {
         return null;
      }
      public function asRes() : SetResPacker
      {
         return null;
      }
      public function tryThrowNotFoundError(param1:*) : void
      {
         
      }
      public function setArtNumS(param1:*, param2:Number, param3:Boolean = false) : ISetResPacker
      {
         return null;
      }
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : ISetResPacker
      {
         return null;
      }
   }
}
