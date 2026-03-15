type Connector = {
  value: string;
  label: string;
  description: string;
  example: string;
  // if not specified defaults to false
  recursiveAllowed?: boolean;
  ordered?: boolean;
};


const causeAndEffectConnector: Connector = {
  value: "causeEffect",
  label: "Cause-Effect",
  description:
    "The Cause-Effect connector is used to show the relationship between a cause and its effect.",
  example:
    "Cause: Richard Owen takes credit for finding the Archaeopteryx fossil. Effect: Gideon Mantell vows to find a fossil that will recover his reputation.",

  ordered: true,
  recursiveAllowed: true,
};

const sequenceConnector: Connector = {
  value: "sequence",
  label: "Sequence",
  description:
    "The Sequence connector is used to show the order in which events occurred. This can be used for Process or Chronology",
  example:
    "First, the team met to discuss the project. Then, they created a plan of action.",
  ordered: true,
};

const elaborationConnector: Connector = {
  value: "elaboration",
  label: "Elaboration",
  description:
    "The Elaboration connector is used to provide more information about an idea by splitting one idea into multiple parts.",
  example:
    "Bake a cake. (Elaboration) 1. Gather ingredients. 2. Mix ingredients. 3. Bake in oven.",
};

const conditionalConnector: Connector = {
  value: "conditional",
  label: "Conditional",
  description:
    "The Conditional connector is used to show that one idea is dependent on another idea.",
  example:
    "If it rains, then the picnic will be canceled, otherwise, it will go ahead.",
  recursiveAllowed: true,
};

export const connectors = [
    causeAndEffectConnector,
    sequenceConnector,
    elaborationConnector,
    conditionalConnector,
]