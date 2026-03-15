import { createContext, useContext, useState } from "react";

// Create the Type of the Context
type UiLayoutContextType = {};

// Create the default values to be used in the context
const defaultValue: UiLayoutContextType = {};

// Create context using the type you just created
export const UiLayoutContext = createContext<UiLayoutContextType>(defaultValue);

// Create the type for the provider
type UiLayoutProviderProps = {
  children: React.ReactNode;
};

// Create a Provider for the context
const UiLayoutProvider: React.FC<UiLayoutProviderProps> = ({ children }) => {
  return (
    <UiLayoutContext.Provider value={{}}>{children}</UiLayoutContext.Provider>
  );
};

// Create a custom hook to consume the context
const useUiLayoutContext = () => {
  const context = useContext(UiLayoutContext);
  if (!context) {
    throw new Error(
      "useUiLayoutContext must be used within a UiLayoutProvider"
    );
  }
  return context;
};

export { UiLayoutProvider, useUiLayoutContext };
