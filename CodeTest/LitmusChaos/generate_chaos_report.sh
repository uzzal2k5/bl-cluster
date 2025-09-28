#!/bin/bash
# generate_chaos_report.sh
# Generates a LitmusChaos report with ChaosResults and runner logs in Markdown format

NAMESPACE="${1:-litmus}"   # Default namespace is 'litmus'
REPORT_FILE="litmus_chaos_report_$(date +%F_%H-%M-%S).md"

echo "# LitmusChaos Test Report" > "$REPORT_FILE"
echo "Generated: $(date)" >> "$REPORT_FILE"
echo "Namespace: $NAMESPACE" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# Fetch all ChaosResults
echo "## ChaosResults Summary" >> "$REPORT_FILE"
echo "| Experiment Name | ChaosEngine | Verdict | Start Time | End Time | FailStep | FailReason |" >> "$REPORT_FILE"
echo "|----------------|------------|--------|------------|---------|---------|------------|" >> "$REPORT_FILE"

CHAOS_RESULTS=$(kubectl get chaosresults -n "$NAMESPACE" -o jsonpath='{.items[*].metadata.name}')

if [[ -z "$CHAOS_RESULTS" ]]; then
    echo "No ChaosResults found in namespace $NAMESPACE"
    echo "No ChaosResults found in namespace $NAMESPACE" >> "$REPORT_FILE"
    exit 0
fi

for cr in $CHAOS_RESULTS; do
    NAME=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.metadata.name}')
    ENGINE=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.spec.engineName}')
    VERDICT=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.status.experimentStatus.verdict}')
    START_TIME=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.status.experimentStatus.startTime}')
    END_TIME=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.status.experimentStatus.endTime}')
    FAIL_STEP=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.status.experimentStatus.failStep}' 2>/dev/null || echo "-")
    FAIL_REASON=$(kubectl get chaosresult "$cr" -n "$NAMESPACE" -o jsonpath='{.status.experimentStatus.failReason}' 2>/dev/null || echo "-")

    echo "| $NAME | $ENGINE | $VERDICT | $START_TIME | $END_TIME | $FAIL_STEP | $FAIL_REASON |" >> "$REPORT_FILE"

    # Fetch runner pod logs
    RUNNER_POD=$(kubectl get pods -n "$NAMESPACE" -l "name=$NAME" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    if [[ -n "$RUNNER_POD" ]]; then
        echo "" >> "$REPORT_FILE"
        echo "### Logs for $RUNNER_POD" >> "$REPORT_FILE"
        echo '```' >> "$REPORT_FILE"
        kubectl logs "$RUNNER_POD" -n "$NAMESPACE" >> "$REPORT_FILE"
        echo '```' >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    fi
done

echo "Report generated: $REPORT_FILE"
