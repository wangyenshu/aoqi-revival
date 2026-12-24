// 2014: decompiled from catalog_formationcatalog_formationcatalog2.swf, a file of 2014 that keeps a copy of Adobe's Flash components (the 2014 library/uiskin, which held them, is lost), taken by tools/gen_core.py.
package fl.managers
{
   import fl.controls.Button;
   import flash.display.InteractiveObject;
   
   public interface IFocusManager
   {
      
      function getFocus() : InteractiveObject;
      
      function deactivate() : void;
      
      function set defaultButton(param1:Button) : void;
      
      function set showFocusIndicator(param1:Boolean) : void;
      
      function get defaultButtonEnabled() : Boolean;
      
      function findFocusManagerComponent(param1:InteractiveObject) : InteractiveObject;
      
      function get nextTabIndex() : int;
      
      function get defaultButton() : Button;
      
      function get showFocusIndicator() : Boolean;
      
      function hideFocus() : void;
      
      function activate() : void;
      
      function showFocus() : void;
      
      function set defaultButtonEnabled(param1:Boolean) : void;
      
      function setFocus(param1:InteractiveObject) : void;
      
      function getNextFocusManagerComponent(param1:Boolean = false) : InteractiveObject;
   }
}

