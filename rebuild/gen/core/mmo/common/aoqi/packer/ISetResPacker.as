// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   public interface ISetResPacker
   {
      
      function set res(param1:*) : void;
      
      function get enabledThrowError() : Boolean;
      
      function set enabledThrowError(param1:Boolean) : void;
      
      function get enabledSkipSelection() : Boolean;
      
      function set enabledSkipSelection(param1:Boolean) : void;
      
      function set errorPreprocessor(param1:Function) : void;
      
      function setText(param1:*, param2:*) : ISetResPacker;
      
      function setVisible(param1:*, param2:Boolean = false) : ISetResPacker;
      
      function setFrame(param1:*, param2:Object) : ISetResPacker;
      
      function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : ISetResPacker;
      
      function setSize(param1:*, param2:Number, param3:Number) : ISetResPacker;
      
      function setPos(param1:*, param2:Number, param3:Number) : ISetResPacker;
      
      function setScale(param1:*, param2:Number, param3:Number) : ISetResPacker;
      
      function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : ISetResPacker;
      
      function setRotation(param1:*, param2:Number) : ISetResPacker;
      
      function setAlpha(param1:*, param2:Number) : ISetResPacker;
      
      function setProperties(param1:*, param2:*) : ISetResPacker;
      
      function setTips(param1:*, param2:* = null) : ISetResPacker;
      
      function setAnything(param1:*, param2:*, param3:Array = null) : ISetResPacker;
      
      function getChild(param1:*) : *;
      
      function hasChild(param1:*) : Boolean;
      
      function setTheChild(param1:*, param2:*) : ISetResPacker;
      
      function asGRes() : SetGResPacker;
      
      function asRes() : SetResPacker;
      
      function setByObj(param1:Object) : void;
      
      function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : ISetResPacker;
      
      function setGTextVar(param1:*, param2:String, param3:String) : ISetResPacker;
      
      function setGTextVarByObj(param1:*, param2:Object) : ISetResPacker;
      
      function setHtmlText(param1:*, param2:String) : ISetResPacker;
      
      function setHyperLinkText(param1:*, param2:*, param3:String) : ISetResPacker;
      
      function setArtNumS(param1:*, param2:Number, param3:Boolean = false) : ISetResPacker;
      
      function setButtonMode(param1:*, param2:Boolean = false) : ISetResPacker;
      
      function setAsBitmap(param1:*) : ISetResPacker;
      
      function setProgressBar(param1:*, param2:Number, param3:Number = -1) : ISetResPacker;
   }
}

